// The request flow of delete-account (#105), with its outside world passed in so tests can
// replace it. Logs only the outcome, never who asked (AGENTS.md §6).

export interface Deps {
  /** The signed-in user's id for a bearer token, or null if the token isn't valid. */
  userId(token: string): Promise<string | null>;
  /** Deletes the account for good. Its rows go with it (`on delete cascade`). Throws on failure. */
  deleteUser(userId: string): Promise<void>;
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

export function createHandler(deps: Deps): (request: Request) => Promise<Response> {
  return async (request) => {
    if (request.method !== "POST") return failure(405, "method_not_allowed");

    // Only the caller's own account, taken from their token: the request has no body to trust.
    const token = bearer(request);
    const userId = token === null ? null : await deps.userId(token);
    if (userId === null) {
      deps.log("unauthorized");
      return failure(401, "unauthorized");
    }

    try {
      await deps.deleteUser(userId);
    } catch (error) {
      deps.log(`failed ${error instanceof Error ? error.name : "unknown"}`);
      return failure(502, "unavailable");
    }
    deps.log("deleted");
    return json(200, { deleted: true });
  };
}
