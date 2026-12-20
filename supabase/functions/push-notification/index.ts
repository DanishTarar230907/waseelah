// Sends a push notification (Firebase Cloud Messaging HTTP v1) for every new row in public.notifications.
//
// Wire-up (see DEVELOPER_GUIDE.md section 8.2):
//   1. supabase secrets set FCM_PROJECT_ID=<firebase project id> FCM_SERVICE_ACCOUNT='<service-account json>'
//   2. supabase functions deploy push-notification --no-verify-jwt
//   3. Dashboard -> Database -> Webhooks -> create: table notifications, event INSERT, type Supabase Edge Function,
//      function push-notification, header  Authorization: Bearer <WEBHOOK_SECRET>  (set the same value with
//      `supabase secrets set WEBHOOK_SECRET=...`).
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided to Edge Functions automatically. The service role key
// must never be put into the Flutter app.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type NotificationRow = { id: string; user_id: string; title: string; body: string; data: Record<string, unknown> };

const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
const serviceAccount = JSON.parse(Deno.env.get("FCM_SERVICE_ACCOUNT") ?? "{}");
const projectId = Deno.env.get("FCM_PROJECT_ID") ?? serviceAccount.project_id;

function b64url(input: ArrayBuffer | string): string {
  const bytes = typeof input === "string" ? new TextEncoder().encode(input) : new Uint8Array(input);
  return btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

// OAuth2 access token for FCM from the service account (JWT bearer flow).
async function accessToken(): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = b64url(JSON.stringify({
    iss: serviceAccount.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const pem = (serviceAccount.private_key as string).replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  const key = await crypto.subtle.importKey("pkcs8", Uint8Array.from(atob(pem), (c) => c.charCodeAt(0)), { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(`${header}.${claim}`));
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion: `${header}.${claim}.${b64url(signature)}` }),
  });
  if (!res.ok) throw new Error(`token exchange failed: ${res.status}`);
  return (await res.json()).access_token as string;
}

Deno.serve(async (req) => {
  if (req.headers.get("Authorization") !== `Bearer ${Deno.env.get("WEBHOOK_SECRET")}`) return new Response("unauthorized", { status: 401 });

  const payload = await req.json();
  const row = payload.record as NotificationRow | undefined;
  if (payload.type !== "INSERT" || !row) return new Response("ignored", { status: 200 });

  const { data: tokens, error } = await supabase.from("device_tokens").select("token").eq("user_id", row.user_id);
  if (error) return new Response(error.message, { status: 500 });
  if (!tokens?.length) return new Response("no devices", { status: 200 });

  const bearer = await accessToken();
  // FCM data values must be strings.
  const data = Object.fromEntries(Object.entries(row.data ?? {}).map(([k, v]) => [k, String(v)]));
  const dead: string[] = [];

  await Promise.all(tokens.map(async ({ token }) => {
    const res = await fetch(`https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`, {
      method: "POST",
      headers: { Authorization: `Bearer ${bearer}`, "Content-Type": "application/json" },
      body: JSON.stringify({ message: { token, notification: { title: row.title, body: row.body }, data } }),
    });
    if (res.status === 404 || res.status === 400) dead.push(token); // unregistered / invalid token
  }));

  if (dead.length) await supabase.from("device_tokens").delete().in("token", dead);
  return new Response(JSON.stringify({ sent: tokens.length - dead.length, removed: dead.length }), { status: 200, headers: { "Content-Type": "application/json" } });
});
