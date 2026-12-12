import { assertEquals } from "@std/assert";
import { empty, maxTextLength } from "./fields.ts";
import { createHandler, type Deps, ReadingRefused } from "./handler.ts";

const user = "00000000-0000-0000-0000-00000000000a";

class Fake implements Deps {
  allowance = 2;
  reads: string[] = [];
  logs: string[] = [];
  reply: unknown = {
    type: { value: "passport", confidence: 0.95 },
    name: { value: "Passport", confidence: 0.9 },
    issued: { value: null, confidence: 0 },
    expires: { value: "2032-04-26", confidence: 0.92 },
  };
  failure: Error | null = null;

  userId(token: string) {
    return Promise.resolve(token === "good" ? user : null);
  }

  claim(userId: string) {
    if (userId !== user) throw new Error("claimed for the wrong user");
    if (this.allowance === 0) return Promise.resolve(false);
    this.allowance--;
    return Promise.resolve(true);
  }

  read(text: string) {
    this.reads.push(text);
    return this.failure ? Promise.reject(this.failure) : Promise.resolve(this.reply);
  }

  log(outcome: string) {
    this.logs.push(outcome);
  }
}

function request(
  { token = "good", body = { text: "PASSPORT\nDate of expiry 26 APR 2032" }, method = "POST" }: {
    token?: string | null;
    body?: unknown;
    method?: string;
  } = {},
) {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (token !== null) headers.Authorization = `Bearer ${token}`;
  return new Request("http://localhost/extract-fields", {
    method,
    headers,
    body: method === "GET" ? undefined : typeof body === "string" ? body : JSON.stringify(body),
  });
}

async function call(fake: Fake, init?: Parameters<typeof request>[0]) {
  const response = await createHandler(fake)(request(init));
  return { status: response.status, body: await response.json() };
}

Deno.test("returns the cleaned fields for a signed-in user", async () => {
  const fake = new Fake();
  const { status, body } = await call(fake);

  assertEquals(status, 200);
  assertEquals(body, {
    type: { value: "passport", confidence: 0.95 },
    name: { value: "Passport", confidence: 0.9 },
    issued: null,
    expires: { value: "2032-04-26", confidence: 0.92 },
  });
  assertEquals(fake.reads, ["PASSPORT\nDate of expiry 26 APR 2032"]);
  assertEquals(fake.allowance, 1);
});

Deno.test("rejects calls without a valid token, before reading or counting", async () => {
  for (const token of [null, "bad"]) {
    const fake = new Fake();
    const { status, body } = await call(fake, { token });
    assertEquals(status, 401);
    assertEquals(body, { error: "unauthorized" });
    assertEquals(fake.reads, []);
    assertEquals(fake.allowance, 2);
  }
});

Deno.test("only POST is allowed", async () => {
  const fake = new Fake();
  assertEquals((await call(fake, { method: "GET" })).status, 405);
});

Deno.test("rejects a bad body without using the allowance", async () => {
  for (
    const body of [
      "not json",
      {},
      { text: 3 },
      { text: "   " },
      { text: "x".repeat(maxTextLength + 1) },
      ["text"],
    ]
  ) {
    const fake = new Fake();
    const { status } = await call(fake, { body });
    assertEquals(status, 400, JSON.stringify(body));
    assertEquals(fake.allowance, 2);
    assertEquals(fake.reads, []);
  }
});

Deno.test("rate-limits once the daily allowance is used", async () => {
  const fake = new Fake();
  assertEquals((await call(fake)).status, 200);
  assertEquals((await call(fake)).status, 200);

  const { status, body } = await call(fake);
  assertEquals(status, 429);
  assertEquals(body, { error: "limited" });
  assertEquals(fake.reads.length, 2);
});

Deno.test("a refusal comes back as empty fields", async () => {
  const fake = new Fake();
  fake.failure = new ReadingRefused();
  const { status, body } = await call(fake);
  assertEquals(status, 200);
  assertEquals(body, empty);
});

Deno.test("a provider failure is a 502", async () => {
  const fake = new Fake();
  fake.failure = new TypeError("network down");
  const { status, body } = await call(fake);
  assertEquals(status, 502);
  assertEquals(body, { error: "unavailable" });
});

Deno.test("a reply with a number in the name has the name dropped", async () => {
  const fake = new Fake();
  fake.reply = { name: { value: "Passport N1234567", confidence: 0.99 } };
  const { body } = await call(fake);
  assertEquals(body, empty);
});

Deno.test("logs only the outcome, never the text or the reply", async () => {
  const fake = new Fake();
  await call(fake);
  await call(fake, { token: "bad" });
  fake.failure = new TypeError("network down");
  await call(fake);
  await call(fake);

  assertEquals(fake.logs, ["ok", "unauthorized", "provider_error TypeError", "limited"]);
  for (const line of fake.logs) {
    assertEquals(line.includes("PASSPORT"), false);
    assertEquals(line.includes("2032"), false);
  }
});
