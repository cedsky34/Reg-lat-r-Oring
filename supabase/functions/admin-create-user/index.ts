import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return Response.json({ error: "Method not allowed" }, { status: 405, headers: corsHeaders });
  }

  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return Response.json({ error: "Authentication required" }, { status: 401, headers: corsHeaders });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    return Response.json({ error: "Server configuration is incomplete" }, { status: 500, headers: corsHeaders });
  }

  const token = authorization.slice("Bearer ".length);
  const callerClient = createClient(supabaseUrl, anonKey);
  const { data: userResult, error: authError } = await callerClient.auth.getUser(token);
  if (authError || !userResult.user) {
    return Response.json({ error: "Invalid session" }, { status: 401, headers: corsHeaders });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const { data: role, error: roleError } = await adminClient
    .from("user_roles")
    .select("role")
    .eq("user_id", userResult.user.id)
    .maybeSingle();
  if (roleError) {
    return Response.json({ error: "Could not verify administrator role" }, { status: 500, headers: corsHeaders });
  }
  if (role?.role !== "admin") {
    return Response.json({ error: "Administrator access required" }, { status: 403, headers: corsHeaders });
  }

  let body: { username?: unknown; password?: unknown };
  try {
    body = await request.json();
  } catch {
    return Response.json({ error: "Invalid JSON body" }, { status: 400, headers: corsHeaders });
  }

  const username = typeof body.username === "string" ? body.username.trim().toLowerCase() : "";
  const password = typeof body.password === "string" ? body.password : "";
  if (!/^[a-z0-9._-]{3,32}$/.test(username)) {
    return Response.json({ error: "Username must be 3-32 letters, numbers, dots, underscores or hyphens" }, { status: 400, headers: corsHeaders });
  }
  if (password.length < 10) {
    return Response.json({ error: "Password must be at least 10 characters" }, { status: 400, headers: corsHeaders });
  }

  const email = `${username}@users.regulator.invalid`;
  const { data: created, error: createError } = await adminClient.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { username },
  });
  if (createError) {
    const status = createError.status === 422 ? 409 : 400;
    return Response.json({ error: createError.message }, { status, headers: corsHeaders });
  }

  return Response.json(
    { id: created.user.id, username },
    { status: 201, headers: corsHeaders },
  );
});
