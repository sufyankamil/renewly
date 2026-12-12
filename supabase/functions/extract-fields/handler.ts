// The request flow of extract-fields, with its outside world passed in so tests can replace it.
// Never logs the scan text or the reply (AGENTS.md §6): only the outcome.

import { clean, empty, type ExtractedFields, maxTextLength } from "./fields.ts";

/** The model declined to read the text. The caller gets empty fields. */
export class ReadingRefused extends Error {}

export interface Deps {
  /** The signed-in user's id for a bearer token, or null if the token isn't valid. */
  userId(token: string): Promise<string | null>;
  /** Takes one reading from the user's daily allowance. False when it is used up. */
  claim(userId: string): Promise<boolean>;
  /** Asks the model to read the text. Returns its raw JSON reply, or throws. */
  read(text: string): Promise<unknown>;
  log(outcome: string): void;
}

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

const failure = (status: number, error: string) => json(status, { error });

function bearer(request: Request): string | null {
  const header = request.headers.get("Authorization") ?? "";
  const match = /^Bearer\s+(\S+)$/i.exec(header);
  return match ? match[1] : null;
}

async function scanText(request: Request): Promise<string | null> {
  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return null;
  }
  if (typeof body !== "object" || body === null) return null;
  const text = (body as Record<string, unknown>).text;
  if (typeof text !== "string") return null;
  const trimmed = text.trim();
  return trimmed.length > 0 && trimmed.length <= maxTextLength ? trimmed : null;
}

export function createHandler(deps: Deps): (request: Request) => Promise<Response> {
  return async (request) => {
    if (request.method !== "POST") return failure(405, "method_not_allowed");

    const token = bearer(request);
    const userId = token === null ? null : await deps.userId(token);
    if (userId === null) {
      deps.log("unauthorized");
      return failure(401, "unauthorized");
    }

    const text = await scanText(request);
    if (text === null) {
      deps.log("bad_request");
      return failure(400, "bad_request");
    }

    if (!await deps.claim(userId)) {
      deps.log("limited");
      return failure(429, "limited");
    }

    let fields: ExtractedFields;
    try {
      fields = clean(await deps.read(text));
    } catch (error) {
      if (error instanceof ReadingRefused) {
        deps.log("refused");
        return json(200, empty);
      }
      deps.log(`provider_error ${error instanceof Error ? error.name : "unknown"}`);
      return failure(502, "unavailable");
    }
    deps.log("ok");
    return json(200, fields);
  };
}
