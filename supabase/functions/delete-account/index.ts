// delete-account (issue #105): deletes the caller's account, as App Store Guideline 5.1.1(v)
// and Google Play require. Every table references auth.users with `on delete cascade`, so the
// account's rows go with it; the family trigger hands ownership over or removes an empty family
// (ADR 0004). Nothing on the user's devices is touched from here.
//
// SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY are provided by the platform.

import { createClient } from "@supabase/supabase-js";
import { createHandler } from "./handler.ts";

const env = (name: string) => {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing ${name}`);
  return value;
};

const supabaseUrl = env("SUPABASE_URL");
const options = { auth: { persistSession: false, autoRefreshToken: false } };
const auth = createClient(supabaseUrl, env("SUPABASE_ANON_KEY"), options);
const admin = createClient(supabaseUrl, env("SUPABASE_SERVICE_ROLE_KEY"), options);

Deno.serve(createHandler({
  async userId(token) {
    const { data, error } = await auth.auth.getUser(token);
    return error || !data.user ? null : data.user.id;
  },

  async deleteUser(userId) {
    // Hard delete (shouldSoftDelete false): the email can sign up again afterwards.
    const { error } = await admin.auth.admin.deleteUser(userId, false);
    if (error) throw new Error(`deleteUser failed: ${error.status ?? "unknown"}`);
  },

  log(outcome) {
    console.log(`delete-account: ${outcome}`);
  },
}));
