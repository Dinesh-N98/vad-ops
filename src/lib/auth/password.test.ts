import "node:test";

import assert from "node:assert/strict";
import { test } from "node:test";
import { hashPassword, verifyPassword } from "./password";

test("password hash verifies a valid password", async () => {
  const hash = await hashPassword("A-long-test-password");
  assert.equal(await verifyPassword("A-long-test-password", hash), true);
});

test("password hash rejects a wrong password", async () => {
  const hash = await hashPassword("A-long-test-password");
  assert.equal(await verifyPassword("different-password", hash), false);
});

test("malformed password hashes fail closed", async () => {
  assert.equal(await verifyPassword("A-long-test-password", "not-a-valid-hash"), false);
  assert.equal(await verifyPassword("A-long-test-password", "scrypt$xyz$xyz"), false);
});

test("two hashes of the same password use different salts", async () => {
  const first = await hashPassword("A-long-test-password");
  const second = await hashPassword("A-long-test-password");
  assert.notEqual(first, second);
});
