# Boojho AI (free)

Boojho answers chat questions from the app's own lessons with Google
Gemini's **free tier**. The app finds the 3 best-matching lessons on the
phone (`lib/services/lesson_finder.dart`); the Edge Function `ask-boojho`
(`supabase/functions/ask-boojho/`) reads those lessons and asks the AI to
answer from them first, in English or Hindi. When the lessons don't have
the answer (or no lesson matches), it answers from general knowledge, only
when sure, and the app then shows no "From the lesson" link. The last few
chat messages are sent too, so follow-up questions make sense.

If the AI is not set up, or the free daily limit is used up, the app still
answers: from Boojho's own facts or from the lesson's key points, with a
"Read the lesson →" link.

## One-time setup (about 5 minutes)

1. Open https://aistudio.google.com and sign in with a Google account.
2. Click **Get API key** → **Create API key**. Copy it. Do NOT paste it in
   chat, in the app or in any file in this project.
3. Open the Supabase dashboard → project `khyrwtbjwkwnshrlebht` →
   **Edge Functions** → **Secrets** → **Add new secret**:
   - Name: `GEMINI_API_KEY`
   - Value: the key you copied
4. Done. Ask Boojho something in the app (run it with `env.json`).

Optional secret `GEMINI_MODEL` picks another model (default
`gemini-flash-latest`, a free-tier model).

## Option B: Groq (free) — use this if the Google key is refused

New Google AI Studio keys start with "AQ." and some Google accounts get
"API key not valid" (401 ACCESS_TOKEN_TYPE_UNSUPPORTED) with them. Groq
also has a free plan (no card):

1. Open https://console.groq.com and sign up / log in.
2. Go to **API Keys** → **Create API Key**, give it a name (e.g. JaKnow),
   copy it (it starts with `gsk_`). Groq shows it only once.
3. Supabase → **Edge Functions** → **Secrets** → add `GROQ_API_KEY` with
   that key → **Save**.

When `GROQ_API_KEY` is saved, Boojho uses Groq (model
`openai/gpt-oss-120b`; optional secret `GROQ_MODEL` picks another) and
ignores the Gemini key. Delete `GROQ_API_KEY` to go back to Gemini.
Free-plan limits are small (about 1,000 questions a day, maybe fewer
later); when they run out, the app answers from the lesson text.

## Keeping it free

- **Never turn on billing** for the Google project that owns the key. With
  no billing, Google can never charge you: when the free limit is reached
  it just says "no" (error 429) until the next day, and the app falls back
  to the lesson text.
- On the free tier Google may use the questions to improve its products.
  Students should not type personal details into the chat.

## Safety

- The key lives only in Supabase secrets, never in the app.
- `ask-boojho` has JWT checking off (the app's publishable key is not a
  JWT, and users who skipped sign-up can chat too). It only accepts short
  questions (300 characters), up to 3 real lesson ids and 6 short chat
  messages, so misuse can only use up the free daily limit.
- To switch the AI off: delete the `GEMINI_API_KEY` and `GROQ_API_KEY` secrets.
- Never add a payment card on Groq either.
