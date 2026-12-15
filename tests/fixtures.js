import { test as base, expect } from "@playwright/test";

// Tredjepartstjenester som ikke er en del av det vi tester. Skyra-surveyen holder
// requests åpne (bl.a. når ingest.skyra.no svarer 503), slik at "networkidle" aldri nås.
const BLOCKED_HOSTS = /^https:\/\/([a-z0-9-]+\.)*skyra\.no\//;

export const test = base.extend({
  context: async ({ context }, use) => {
    await context.route(BLOCKED_HOSTS, (route) => route.abort());
    await use(context);
  },
});

export { expect };
