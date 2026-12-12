// extract-fields (issue #63, ADR 0003): turns a scan's redacted OCR text into document fields
// with Claude. Images never reach it; the text and the reply are neither stored nor logged.
//
// Secrets: ANTHROPIC_API_KEY (set with `supabase secrets set`). SUPABASE_URL,
// SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY are provided by the platform.

import Anthropic from "@anthropic-ai/sdk";
import { createClient } from "@supabase/supabase-js";
import { instructions, prompt, replySchema } from "./fields.ts";
import { createHandler, ReadingRefused } from "./handler.ts";

const env = (name: string) => {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing ${name}`);
  return value;
};

const supabaseUrl = env("SUPABASE_URL");
const auth = createClient(supabaseUrl, env("SUPABASE_ANON_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});
const service = createClient(supabaseUrl, env("SUPABASE_SERVICE_ROLE_KEY"), {
  auth: { persistSession: false, autoRefreshToken: false },
});
const anthropic = new Anthropic({
  apiKey: env("ANTHROPIC_API_KEY"),
  timeout: 30_000,
  maxRetries: 1,
});

const model = "claude-opus-5-5";

Deno.serve(createHandler({
  async userId(token) {
    const { data, error } = await auth.auth.getUser(token);
    return error || !data.user ? null : data.user.id;
  },

  async claim(userId) {
    const { data, error } = await service.rpc("claim_extraction", { p_user: userId });
    if (error) throw new Error(`claim_extraction failed: ${error.code}`);
    return data === true;
  },

  async read(text) {
    const response = await anthropic.beta.messages.create({
      model,
      max_tokens: 8000,
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      output_config: {
        effort: "low",
        format: { type: "json_schema", schema: replySchema },
      },
      system: instructions,
      messages: [{ role: "user", content: prompt(text) }],
    });
    if (response.stop_reason === "refusal") throw new ReadingRefused();
    const reply = response.content.find((block) => block.type === "text");
    if (!reply || reply.type !== "text") throw new Error("No text in the reply");
    return JSON.parse(reply.text);
  },

  log(outcome) {
    console.log(`extract-fields: ${outcome}`);
  },
}));
