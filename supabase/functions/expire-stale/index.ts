// Calls public.expire_stale() so old requests and listings expire even without pg_cron.
// Schedule it from Dashboard -> Edge Functions -> Schedule (every 10 minutes) with header
// Authorization: Bearer <WEBHOOK_SECRET>.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

Deno.serve(async (req) => {
  if (req.headers.get("Authorization") !== `Bearer ${Deno.env.get("WEBHOOK_SECRET")}`) return new Response("unauthorized", { status: 401 });
  const { data, error } = await supabase.rpc("expire_stale");
  if (error) return new Response(error.message, { status: 500 });
  return new Response(JSON.stringify({ expired: data }), { status: 200, headers: { "Content-Type": "application/json" } });
});
