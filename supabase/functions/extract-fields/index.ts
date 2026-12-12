// extract-fields (issue #63, ADR 0003): turns a scan's redacted OCR text into document fields
// with Gemini. Images never reach it; the text and the reply are neither stored nor logged here.
// On Gemini's free tier, Google may use the text to improve its products (ADR 0003).
//
// Secrets: GEMINI_API_KEY (set with `supabase secrets set`); optional GEMINI_MODEL.
// SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY are provided by the platform.

import { FinishReason, GoogleGenAI } from "@google/genai";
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
const gemini = new GoogleGenAI({ apiKey: env("GEMINI_API_KEY") });

const model = Deno.env.get("GEMINI_MODEL") || "gemini-3.5-flash-lite";

// Reasons Gemini stops without an answer because of its safety rules.
const refusals = new Set<string>([
  FinishReason.SAFETY,
  FinishReason.PROHIBITED_CONTENT,
  FinishReason.BLOCKLIST,
  FinishReason.SPII,
]);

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
    const response = await gemini.models.generateContent({
      model,
      contents: prompt(text),
      config: {
        systemInstruction: instructions,
        responseMimeType: "application/json",
        responseJsonSchema: replySchema,
        temperature: 0,
        abortSignal: AbortSignal.timeout(30_000),
      },
    });
    const finish = response.candidates?.[0]?.finishReason;
    if (response.promptFeedback?.blockReason || (finish && refusals.has(finish))) {
      throw new ReadingRefused();
    }
    if (!response.text) throw new Error("No text in the reply");
    return JSON.parse(response.text);
  },

  log(outcome) {
    console.log(`extract-fields: ${outcome}`);
  },
}));
