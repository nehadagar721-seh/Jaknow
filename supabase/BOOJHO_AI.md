# Boojho AI (free)

Boojho answers chat questions from the app's own lessons with Google
Gemini's **free tier**. The app finds the 3 best-matching lessons on the
phone (`lib/services/lesson_finder.dart`); the Edge Function `ask-boojho`
(`supabase/functions/ask-boojho/`) reads those lessons and asks Gemini to
answer ONLY from them, in English or Hindi.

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
- To switch the AI off: delete the `GEMINI_API_KEY` secret.
