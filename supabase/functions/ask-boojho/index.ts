// ask-boojho: Boojho's AI answers.
//
// The app finds the (up to 3) lessons that best match a question and sends
// their ids here with the question. This function reads those lessons from
// the `lessons` table and asks Google Gemini to answer ONLY from them, as
// Boojho, in English or Hindi. If the answer is not in the lessons, Boojho
// says he doesn't know yet (no made-up facts).
//
// The Gemini key is a Supabase secret (GEMINI_API_KEY), never in the app.
// It is a FREE key from Google AI Studio: as long as billing is not turned
// on for its Google project, it can never cost money; when the free daily
// limit is used up, Gemini says no and the app answers from the lesson
// itself instead. Optional secret GEMINI_MODEL picks the model.
// Or GROQ_API_KEY: a free Groq key (used first when saved; optional
// GROQ_MODEL, default openai/gpt-oss-120b), for Google accounts whose new
// "AQ." Gemini keys are refused.
// Setup steps: supabase/BOOJHO_AI.md.
//
// Request (POST, JSON):
//   { question: string, language: "en" | "hi", lessonIds: string[],
//     history?: { from: "user" | "boojho", text: string }[] }
// Reply: { answer: string } or { error: string } (the app then falls back).

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const MAX_QUESTION = 300; // characters
const MAX_LESSONS = 3;
const MAX_HISTORY = 6; // messages
const MAX_HISTORY_TEXT = 600; // characters per message

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function reply(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

type Section = { heading: string; text: string };
type LessonRow = {
  id: string;
  title: string;
  key_points: string[];
  remember: string;
  sections: Section[];
};

/// One lesson as plain notes for the AI.
function notes(l: LessonRow): string {
  const parts = [
    `LESSON: ${l.title}`,
    "Key points:",
    ...(l.key_points ?? []).map((k) => `- ${k}`),
    `Remember: ${l.remember}`,
    ...(l.sections ?? []).map((s) => `${s.heading}: ${s.text}`),
  ];
  return parts.join("\n");
}

function instructions(language: string): string {
  const lang = language === "hi"
    ? "Answer in simple Hindi, written in Devanagari script (the lesson notes are in English; translate what you use)."
    : "Answer in simple English.";
  return [
    "You are Boojho, the friendly cartoon guide of JaKnow, a general knowledge app for Indian school students (Class 5 to 12) and exam learners.",
    "Answer the student's question using ONLY the lesson notes given below. Do not add facts, dates or names that are not in the notes.",
    "If the notes do not contain the answer, say kindly that you don't know that one yet, and mention what your lessons do cover. Never guess.",
    "The student cannot see the notes: call them 'my lessons' or 'the lesson', never 'notes' or 'the notes you gave me'.",
    "If the question is not about studies, or is unkind or unsafe, gently bring the student back to learning.",
    lang,
    "Keep it short: 2 to 5 short sentences, warm and encouraging, like a friendly older student. Plain text only: no lists, no bullet points, no markdown, no emojis, because your answer is also read aloud.",
    "When the student asks to explain simply, use very easy words and one small example from the notes. When they ask for more, give other details from the notes.",
  ].join("\n");
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return reply({ error: "Use POST." }, 405);

  // Spaces or quote marks pasted in with a key are ignored.
  const clean = (v?: string) => (v ?? "").trim().replace(/^["']+|["']+$/g, "").trim();
  const groqKey = clean(Deno.env.get("GROQ_API_KEY"));
  const key = clean(Deno.env.get("GEMINI_API_KEY"));
  if (!groqKey && !key) {
    // Names only (never values), to spot a misspelt secret name.
    const similar = Object.keys(Deno.env.toObject()).filter((k) =>
      /GEMINI|GROQ|GOOGLE|API_KEY/i.test(k)
    );
    return reply({ error: "Boojho AI is not set up yet.", similar }, 503);
  }
  const model = Deno.env.get("GEMINI_MODEL") || "gemini-flash-latest";

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return reply({ error: "Send JSON." }, 400);
  }

  const question = String(body.question ?? "").trim().slice(0, MAX_QUESTION);
  const language = body.language === "hi" ? "hi" : "en";
  const ids = Array.isArray(body.lessonIds)
    ? body.lessonIds.map(String).slice(0, MAX_LESSONS)
    : [];
  const history = Array.isArray(body.history)
    ? (body.history as Record<string, unknown>[]).slice(-MAX_HISTORY)
    : [];
  if (!question || ids.length === 0) {
    return reply({ error: "Need a question and at least one lesson." }, 400);
  }

  // Only real lessons from our own Library are used as notes.
  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
  const { data, error } = await db
    .from("lessons")
    .select("id, title, key_points, remember, sections")
    .in("id", ids);
  if (error || !data || data.length === 0) {
    return reply({ error: "Those lessons were not found." }, 404);
  }
  // Keep the app's order (best match first).
  const lessons = (data as LessonRow[]).sort((a, b) =>
    ids.indexOf(a.id) - ids.indexOf(b.id)
  );

  const contents = [
    ...history.map((m) => ({
      role: m.from === "boojho" ? "model" : "user",
      parts: [{ text: String(m.text ?? "").slice(0, MAX_HISTORY_TEXT) }],
    })),
    {
      role: "user",
      parts: [{
        text: `LESSON NOTES:\n\n${
          lessons.map(notes).join("\n\n")
        }\n\nSTUDENT'S QUESTION: ${question}`,
      }],
    },
  ];

  // Groq (free plan) when its key is saved: an OpenAI-style chat API.
  if (groqKey) {
    try {
      const res = await fetch(
        "https://api.groq.com/openai/v1/chat/completions",
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${groqKey}`,
          },
          body: JSON.stringify({
            model: Deno.env.get("GROQ_MODEL") || "openai/gpt-oss-120b",
            messages: [
              { role: "system", content: instructions(language) },
              ...contents.map((c) => ({
                role: c.role === "model" ? "assistant" : "user",
                content: c.parts.map((p) => p.text).join(""),
              })),
            ],
            temperature: 0.3,
            max_completion_tokens: 2048,
            reasoning_effort: "low",
          }),
          signal: AbortSignal.timeout(25000),
        },
      );
      if (!res.ok) {
        // 429 = the free limit is used up.
        console.log("Groq error", res.status, (await res.text()).slice(0, 300));
        return reply({ error: `AI unavailable (${res.status}).` }, 502);
      }
      const out = await res.json();
      const answer = String(out?.choices?.[0]?.message?.content ?? "")
        .replace(/[*#_`]/g, "")
        .trim();
      if (!answer) return reply({ error: "Empty answer." }, 502);
      return reply({ answer });
    } catch (e) {
      console.log("Groq call failed", String(e));
      return reply({ error: "AI unavailable." }, 502);
    }
  }

  try {
    const url =
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
    const payload = JSON.stringify({
      systemInstruction: { parts: [{ text: instructions(language) }] },
      contents,
      generationConfig: { temperature: 0.3, maxOutputTokens: 2048 },
    });
    // Google has two kinds of key: the older "AIza..." keys and the newer
    // "AQ." keys from AI Studio. Try the usual header first, then the
    // other ways Google accepts a key, in case one isn't supported yet.
    const ways: [string, string, Record<string, string>][] = [
      ["header", url, { "x-goog-api-key": key }],
      ["query", `${url}?key=${encodeURIComponent(key)}`, {}],
      ["bearer", url, { Authorization: `Bearer ${key}` }],
    ];
    let res: Response | null = null;
    for (const [way, address, headers] of ways) {
      res = await fetch(address, {
        method: "POST",
        headers: { "Content-Type": "application/json", ...headers },
        body: payload,
        signal: AbortSignal.timeout(25000),
      });
      if (res.status !== 401 && res.status !== 400) break;
      // Google keys: "AIza..." (39) or "AQ." (newer); never log the key.
      console.log(
        "Gemini error",
        res.status,
        `way ${way}, key starts AIza: ${key.startsWith("AIza")}, AQ.: ${
          key.startsWith("AQ.")
        }, length ${key.length}`,
        (await res.text()).slice(0, 300),
      );
    }
    if (!res!.ok) {
      // 429 = the free daily limit is used up.
      if (res!.status !== 401 && res!.status !== 400) {
        console.log("Gemini error", res!.status, (await res!.text()).slice(0, 300));
      }
      return reply({ error: `AI unavailable (${res!.status}).` }, 502);
    }
    const out = await res!.json();
    const answer = (out?.candidates?.[0]?.content?.parts ?? [])
      .filter((p: Record<string, unknown>) => !p.thought)
      .map((p: Record<string, unknown>) => String(p.text ?? ""))
      .join("")
      .replace(/[*#_`]/g, "")
      .trim();
    if (!answer) return reply({ error: "Empty answer." }, 502);
    return reply({ answer });
  } catch (e) {
    console.log("Gemini call failed", String(e));
    return reply({ error: "AI unavailable." }, 502);
  }
});
