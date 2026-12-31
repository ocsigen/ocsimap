// Browser tests of Ocsimap: `npm install`, then `npx playwright test` here.
// They use the server on port E2E_PORT (8080 by default), and start it if
// necessary. Its database, described in Makefile.options, must be running.
// E2E_BROWSERS lists the browsers (chromium by default; firefox, webkit). Each
// one runs the tests in a large window and on a phone.
"use strict";
const { defineConfig, devices } = require("@playwright/test");

const port = Number(process.env.E2E_PORT || 8080);
const url = `http://localhost:${port}/`;
const wide = {
  chromium: "Desktop Chrome",
  firefox: "Desktop Firefox",
  webkit: "Desktop Safari",
};
const phone = { viewport: { width: 390, height: 844 }, hasTouch: true };

module.exports = defineConfig({
  testDir: ".",
  globalSetup: require.resolve("./setup.js"),
  forbidOnly: !!process.env.CI,
  projects: (process.env.E2E_BROWSERS || "chromium")
    .split(",")
    .flatMap((name) => {
      const use = { ...devices[wide[name]], locale: "fr-FR" };
      return [
        { name, use },
        { name: `${name}-phone`, use: { ...use, ...phone } },
      ];
    }),
  use: { baseURL: url },
  webServer: {
    command: `make -C ../.. test.byte TEST_PORT=${port}`,
    url,
    reuseExistingServer: true,
    timeout: 600_000,
  },
});
