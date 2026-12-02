import test from "node:test";
import assert from "node:assert/strict";
import path from "node:path";
import { configuration } from "../src/config.js";

const production = {
  NODE_ENV: "production",
  JWT_SECRET: "a".repeat(64),
  DATABASE_URL: "postgresql://user:password@internal-host/skillconnect",
};

test("production uses explicit host, origin and proxy settings", () => {
  const config = configuration({
    ...production,
    ALLOWED_HOSTS: "api.example.com",
    PUBLIC_ORIGIN: "https://api.example.com",
    TRUST_PROXY: "1",
    PORT: "10000",
    MEDIA_DIR: "/data/media",
    DEMO_PAYMENTS: "true",
  });
  assert.deepEqual(config.hosts, ["api.example.com"]);
  assert.equal(config.publicOrigin, "https://api.example.com");
  assert.equal(config.trustProxy, 1);
  assert.equal(config.port, 10000);
  assert.equal(config.host, "0.0.0.0");
  assert.equal(config.mediaDir, path.resolve("/data/media"));
  assert.equal(config.demoPayments, false);
});

test("production rejects missing or wildcard host settings", () => {
  assert.throws(() => configuration(production), /ALLOWED_HOSTS/);
  assert.throws(
    () => configuration({ ...production, ALLOWED_HOSTS: "*" }),
    /ALLOWED_HOSTS/,
  );
});
