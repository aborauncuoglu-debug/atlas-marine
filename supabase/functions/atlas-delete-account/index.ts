import { createClient } from "npm:@supabase/supabase-js@2";

const allowedOrigins = new Set([
  "https://atlasmarine.com.co",
  "https://aborauncuoglu-debug.github.io",
  "http://localhost:3000",
]);

function corsHeaders(origin: string | null) {
  const allowed = origin && allowedOrigins.has(origin) ? origin : "https://aborauncuoglu-debug.github.io";
  return {
    "Access-Control-Allow-Origin": allowed,
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Vary": "Origin",
  };
}

function json(body: unknown, status = 200, origin: string | null = null) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders(origin), "Content-Type": "application/json" },
  });
}

async function collectFiles(admin: ReturnType<typeof createClient>, bucket: string, path: string): Promise<string[]> {
  const found: string[] = [];
  let offset = 0;
  const pageSize = 500;
  while (true) {
    const { data, error } = await admin.storage.from(bucket).list(path, { limit: pageSize, offset });
    if (error) throw new Error(`Storage list failed for ${bucket}: ${error.message}`);
    const entries = data ?? [];
    for (const entry of entries) {
      const fullPath = path ? `${path}/${entry.name}` : entry.name;
      if (entry.id || entry.metadata) found.push(fullPath);
      else found.push(...await collectFiles(admin, bucket, fullPath));
    }
    if (entries.length < pageSize) break;
    offset += pageSize;
  }
  return found;
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("Origin");
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders(origin) });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405, origin);
  if (origin && !allowedOrigins.has(origin)) return json({ error: "Origin not allowed" }, 403, origin);

  const authHeader = req.headers.get("Authorization") ?? "";
  const token = authHeader.replace(/^Bearer\s+/i, "");
  if (!token || token === authHeader) return json({ error: "Authentication required" }, 401, origin);

  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !anonKey || !serviceKey) return json({ error: "Server configuration incomplete" }, 500, origin);

  const userClient = createClient(url, anonKey, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser(token);
  if (userError || !userData.user) return json({ error: "Invalid session" }, 401, origin);
  const lastSignInAt = userData.user.last_sign_in_at ? Date.parse(userData.user.last_sign_in_at) : 0;
  if (!lastSignInAt || Date.now() - lastSignInAt > 10 * 60 * 1000) return json({ error: "Please reauthenticate before deleting your account" }, 403, origin);

  let body: { confirmation?: string };
  try { body = await req.json(); } catch { return json({ error: "Invalid request body" }, 400, origin); }
  if (body.confirmation !== "HESABIMI SİL") return json({ error: "Confirmation text mismatch" }, 400, origin);

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const userId = userData.user.id;

  try {
    for (const bucket of ["avatars", "post-media", "story-media"]) {
      const files = await collectFiles(admin, bucket, userId);
      for (let i = 0; i < files.length; i += 100) {
        const { error } = await admin.storage.from(bucket).remove(files.slice(i, i + 100));
        if (error) throw new Error(`Storage cleanup failed for ${bucket}: ${error.message}`);
      }
    }
    // The profile table is populated by an Auth trigger but has no FK to auth.users.
    // Delete it explicitly; its verified CASCADE relationships remove dependent social data.
    const { error: profileDeleteError } = await admin.from("profiles").delete().eq("id", userId);
    if (profileDeleteError) throw new Error(`Profile cleanup failed: ${profileDeleteError.message}`);

    const { error: deleteError } = await admin.auth.admin.deleteUser(userId);
    if (deleteError) throw new Error(`Account deletion failed: ${deleteError.message}`);
    return json({ success: true }, 200, origin);
  } catch (error) {
    return json({ error: error instanceof Error ? error.message : "Account deletion failed" }, 500, origin);
  }
});