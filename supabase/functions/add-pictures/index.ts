// add-pictures: copies picture-quiz photos into the public Storage bucket
// `pictures`, so new pictures reach the app without a new APK.
//
// POST with the header `x-job-key: <key from Vault>` (the same key as the
// news job, checked with news_job_key_ok) and a body like
//   {"items": [{"key": "kuno_cheetah", "url": "https://upload.wikimedia.org/..."}]}
// Each photo is saved as <key>.jpg (or .png). Only freely licensed photos
// from Wikimedia, or pictures from the JaKnow GitHub repository, are
// accepted. The question rows are added separately (supabase/pictures.sql).
// {"remove": ["old_copy.jpg"]} deletes files from the bucket (e.g. the
// candidate copies that were looked at but not chosen).

import { createClient } from "jsr:@supabase/supabase-js@2";

const ALLOWED = [
  "https://upload.wikimedia.org/wikipedia/commons/",
  "https://raw.githubusercontent.com/nehadagar721-seh/Jaknow/",
];
const MAX_BYTES = 2 * 1024 * 1024;

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body, null, 2), {
    status,
    headers: { "Content-Type": "application/json" },
  });

type Item = { key: string; url: string };

Deno.serve(async (req) => {
  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
  const jobKey = req.headers.get("x-job-key") ?? "";
  const { data: ok } = await db.rpc("news_job_key_ok", { p_key: jobKey });
  if (ok !== true) return json({ error: "Not allowed" }, 401);

  let items: Item[] = [];
  let remove: string[] = [];
  try {
    const body = await req.json();
    items = body.items ?? [];
    remove = (body.remove ?? []).filter((p: string) =>
      /^[a-z0-9_]{2,60}\.(jpg|png)$/.test(p)
    );
  } catch (_) {
    return json({ error: "Send JSON: {items: [{key, url}]}" }, 400);
  }
  let removed: string[] = [];
  if (remove.length > 0) {
    const { data, error } = await db.storage.from("pictures").remove(remove);
    if (error) return json({ error: error.message }, 500);
    removed = (data ?? []).map((f) => f.name);
  }

  const results = [];
  for (const { key, url } of items.slice(0, 25)) {
    if (!/^[a-z0-9_]{2,60}$/.test(key ?? "")) {
      results.push({ key, error: "bad key" });
      continue;
    }
    if (!ALLOWED.some((a) => (url ?? "").startsWith(a))) {
      results.push({ key, error: "url not allowed" });
      continue;
    }
    try {
      const res = await fetch(url, {
        headers: { "User-Agent": "JaKnowQuizBuilder/1.0 (educational quiz app)" },
      });
      if (!res.ok) throw new Error(`download ${res.status}`);
      const bytes = new Uint8Array(await res.arrayBuffer());
      if (bytes.length < 5000 || bytes.length > MAX_BYTES) {
        throw new Error(`size ${bytes.length}`);
      }
      const png = bytes[0] === 0x89 && bytes[1] === 0x50;
      const jpg = bytes[0] === 0xff && bytes[1] === 0xd8;
      if (!png && !jpg) throw new Error("not a JPEG or PNG");
      const path = `${key}.${png ? "png" : "jpg"}`;
      const { error } = await db.storage.from("pictures").upload(path, bytes, {
        upsert: true,
        contentType: png ? "image/png" : "image/jpeg",
        cacheControl: "604800",
      });
      if (error) throw new Error(error.message);
      results.push({ key, path, bytes: bytes.length });
    } catch (e) {
      results.push({ key, error: String((e as Error).message ?? e) });
    }
  }
  return json({ results, removed });
});
