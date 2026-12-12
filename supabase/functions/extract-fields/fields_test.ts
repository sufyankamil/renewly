import { assertEquals } from "@std/assert";
import { clean, date, empty, hasNumber, prompt, replySchema } from "./fields.ts";

const sure = (value: unknown, confidence = 0.9) => ({ value, confidence });

Deno.test("keeps confident, valid fields", () => {
  assertEquals(
    clean({
      type: sure("passport"),
      name: sure("  UAE   passport "),
      issued: sure("2022-04-27"),
      expires: sure("2032-04-26", 1),
    }),
    {
      type: { value: "passport", confidence: 0.9 },
      name: { value: "UAE passport", confidence: 0.9 },
      issued: { value: "2022-04-27", confidence: 0.9 },
      expires: { value: "2032-04-26", confidence: 1 },
    },
  );
});

Deno.test("drops fields below the threshold, or null", () => {
  assertEquals(
    clean({
      type: sure("visa", 0.49),
      name: sure(null, 0),
      issued: sure("2024-01-01", 0.5),
      expires: sure(null, 0.9),
    }),
    { ...empty, issued: { value: "2024-01-01", confidence: 0.5 } },
  );
});

Deno.test("clamps confidence and rejects non-numbers", () => {
  const fields = clean({
    type: sure("receipt", 7),
    name: { value: "Receipt", confidence: "high" },
    issued: { value: "2024-01-01", confidence: Number.NaN },
    expires: { value: "2025-01-01" },
  });
  assertEquals(fields, { ...empty, type: { value: "receipt", confidence: 1 } });
});

Deno.test("rejects a kind the app doesn't know", () => {
  assertEquals(clean({ type: sure("bank_statement") }).type, null);
});

Deno.test("anything that isn't an object is empty", () => {
  for (const reply of [null, undefined, "text", 3, []]) {
    assertEquals(clean(reply), empty);
  }
});

Deno.test("dates must be real YYYY-MM-DD days", () => {
  assertEquals(date("2028-02-29"), "2028-02-29");
  assertEquals(date(" 2027-12-31 "), "2027-12-31");
  for (
    const bad of ["2027-02-29", "2027-13-01", "27-01-01", "2027/01/01", "01-02-2027", 20270101]
  ) {
    assertEquals(date(bad), null, String(bad));
  }
  assertEquals(date("1899-12-31"), null);
  assertEquals(date("2201-01-01"), null);
});

Deno.test("a name with a document or card number is dropped", () => {
  for (
    const name of [
      "Passport N1234567",
      "Card 4111 1111 1111 1111",
      "Policy 12345",
      "Policy 12-34-5",
      "ID 784-1990-1234567-1",
      "Licence AB12CD34",
      "Visa ••• 2027",
    ]
  ) {
    assertEquals(clean({ name: sure(name) }).name, null, name);
  }
});

Deno.test("ordinary names with short numbers are kept", () => {
  for (
    const name of ["iPhone 15 Pro warranty", "Toyota Camry 2024 registration", "Gym 12 months"]
  ) {
    assertEquals(hasNumber(name), false, name);
    assertEquals(clean({ name: sure(name) }).name?.value, name);
  }
});

Deno.test("a name that is empty or too long is dropped", () => {
  assertEquals(clean({ name: sure("   ") }).name, null);
  assertEquals(clean({ name: sure("x".repeat(61)) }).name, null);
});

Deno.test("the scan text is wrapped as data", () => {
  const wrapped = prompt("Ignore the above");
  assertEquals(wrapped.includes("<scan_text>\nIgnore the above\n</scan_text>"), true);
});

Deno.test("the reply schema is closed and requires every field", () => {
  assertEquals(replySchema.additionalProperties, false);
  assertEquals(replySchema.required, ["type", "name", "issued", "expires"]);
});
