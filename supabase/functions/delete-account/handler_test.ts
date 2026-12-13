import { assertEquals } from "@std/assert";
import { createHandler, type Deps } from "./handler.ts";

const user = "00000000-0000-0000-0000-00000000000a";

class Fake implements Deps {
  deleted: string[] = [];
  logs: string[] = [];
  failure: Error | null = null;

  userId(token: string) {
    return Promise.resolve(token === "good" ? user : null);
  }

  deleteUser(userId: string) {
    if (this.failure) return Promise.reject(this.failure);
    this.deleted.push(userId);
    return Promise.resolve();
  }

  log(outcome: string) {
    this.logs.push(outcome);
  }
}

function request({ token = "good", method = "POST", body }: {
  token?: string | null;
  method?: string;
  body?: unknown;
} = {}) {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (token !== null) headers.Authorization = `Bearer ${token}`;
  return new Request("http://localhost/delete-account", {
    method,
    headers,
    body: method === "GET" ? undefined : JSON.stringify(body ?? {}),
  });
}

Deno.test("deletes the caller's account", async () => {
  const fake = new Fake();
  const response = await createHandler(fake)(request());
  assertEquals(response.status, 200);
  assertEquals(await response.json(), { deleted: true });
  assertEquals(fake.deleted, [user]);
  assertEquals(fake.logs, ["deleted"]);
});

Deno.test("deletes only the token's account, whatever the body says", async () => {
  const fake = new Fake();
  await createHandler(fake)(request({ body: { userId: "someone-else" } }));
  assertEquals(fake.deleted, [user]);
});

Deno.test("refuses without a valid token", async () => {
  for (const token of [null, "bad"]) {
    const fake = new Fake();
    const response = await createHandler(fake)(request({ token }));
    assertEquals(response.status, 401);
    assertEquals(await response.json(), { error: "unauthorized" });
    assertEquals(fake.deleted, []);
    assertEquals(fake.logs, ["unauthorized"]);
  }
});

Deno.test("only accepts POST", async () => {
  const fake = new Fake();
  const response = await createHandler(fake)(request({ method: "GET" }));
  assertEquals(response.status, 405);
  assertEquals(fake.deleted, []);
});

Deno.test("reports a failed deletion without details", async () => {
  const fake = new Fake();
  fake.failure = new TypeError("network");
  const response = await createHandler(fake)(request());
  assertEquals(response.status, 502);
  assertEquals(await response.json(), { error: "unavailable" });
  assertEquals(fake.logs, ["failed TypeError"]);
});
