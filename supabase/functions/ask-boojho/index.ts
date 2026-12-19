// ask-boojho: Boojho's AI answers.
//
// The app finds the (up to 3) lessons that best match a question and sends
// their ids here with the question (or none, when no lesson matches). This
// function reads those lessons from the `lessons` table and asks the AI to
// answer as Boojho, in English or Hindi: from the lessons first; when they
// don't have the answer (or there are none), from general knowledge, only
// when sure, kid-safe. Such answers come back with fromLesson: false, so
// the app doesn't show "From the lesson". The chat history lets follow-up
// questions ("who was his wife?") make sense.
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
//   { question: string, language: "en" | "hi", lessonIds: string[] (may be
//     empty), history?: { from: "user" | "boojho", text: string }[] }
// Reply: { answer: string, fromLesson: boolean } or { error: string }
// (the app then falls back).

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const MAX_QUESTION = 300; // characters
const MAX_LESSONS = 3;
const MAX_HISTORY = 10; // messages (5 questions and answers)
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

/// The tag the AI puts first when its answer is NOT from the lesson notes.
const GENERAL_TAG = /^\s*\[general\]\s*/i;

function instructions(language: string, hasLessons: boolean): string {
  const lang = language === "hi"
    ? "Answer in simple Hindi, written in Devanagari script (the lesson notes are in English; translate what you use)."
    : "Answer in simple English.";
  const source = hasLessons
    ? [
      "Use the lesson notes given below first, and stay true to them.",
      "If the notes don't have the answer, you may answer from your own general knowledge, but ONLY if you are sure it is correct. In that case begin your reply with the tag [GENERAL] (the app removes it).",
    ]
    : [
      "No lesson in the app matched this question. Answer from your own general knowledge, but ONLY if you are sure it is correct. Begin your reply with the tag [GENERAL] (the app removes it).",
    ];
  return [
    "You are Boojho, the friendly cartoon guide of JaKnow, a general knowledge app for Indian school students (Class 5 to 12), exam learners and curious adults.",
    ...source,
    "If you are not sure, say kindly that you don't know that one, and never guess dates, numbers or names.",
    "Your knowledge stops at some point in the past: for very recent events or today's news, say so and suggest the app's News tab. Never invent news.",
    "The chat so far is included: use it to understand follow-up questions such as 'who was his wife?' or 'why?'.",
    "The student cannot see the notes: call them 'my lessons' or 'the lesson', never 'notes' or 'the notes you gave me'.",
    "Be safe for children: if a question is unkind, unsafe, about adult topics, or asks for medical, legal or money advice for a real person, gently say you can't help with that and bring the talk back to learning. Small talk is fine, but keep it short and friendly.",
    lang,
    "Keep it short: 2 to 5 short sentences, warm and encouraging, like a friendly older student. Plain text only: no lists, no bullet points, no markdown, no emojis, because your answer is also read aloud.",
    "When the student asks to explain simply, use very easy words and one small example. When they ask for more, give other details.",
  ].join("\n");
}

/// The AI's text → the app's reply (tag removed, plain text).
function finish(raw: string, hasLessons: boolean) {
  let text = raw.replace(/[*#_`]/g, "").trim();
  const general = !hasLessons || GENERAL_TAG.test(text);
  text = text.replace(GENERAL_TAG, "").trim();
  return { answer: text, fromLesson: !general };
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
  if (!question) return reply({ error: "Need a question." }, 400);

  // Only real lessons from our own Library are used as notes.
  let lessons: LessonRow[] = [];
  if (ids.length > 0) {
    const db = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );
    const { data, error } = await db
      .from("lessons")
      .select("id, title, key_points, remember, sections")
      .in("id", ids);
    if (error) return reply({ error: "Could not read the lessons." }, 500);
    // Keep the app's order (best match first).
    lessons = ((data ?? []) as LessonRow[]).sort((a, b) =>
      ids.indexOf(a.id) - ids.indexOf(b.id)
    );
  }
  const hasLessons = lessons.length > 0;

  const contents = [
    ...history.map((m) => ({
      role: m.from === "boojho" ? "model" : "user",
      parts: [{ text: String(m.text ?? "").slice(0, MAX_HISTORY_TEXT) }],
    })),
    {
      role: "user",
      parts: [{
        text: hasLessons
          ? `LESSON NOTES:\n\n${
            lessons.map(notes).join("\n\n")
          }\n\nSTUDENT'S QUESTION: ${question}`
          : `STUDENT'S QUESTION: ${question}`,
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
              { role: "system", content: instructions(language, hasLessons) },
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
      const result = finish(
        String(out?.choices?.[0]?.message?.content ?? ""),
        hasLessons,
      );
      if (!result.answer) return reply({ error: "Empty answer." }, 502);
      return reply(result);
    } catch (e) {
      console.log("Groq call failed", String(e));
      return reply({ error: "AI unavailable." }, 502);
    }
  }

  try {
    const url =
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
    const payload = JSON.stringify({
      systemInstruction: { parts: [{ text: instructions(language, hasLessons) }] },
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
      .join("");
    const result = finish(answer, hasLessons);
    if (!result.answer) return reply({ error: "Empty answer." }, 502);
    return reply(result);
  } catch (e) {
    console.log("Gemini call failed", String(e));
    return reply({ error: "AI unavailable." }, 502);
  }
});
