// Helpers of the browser tests
"use strict";
const { expect } = require("@playwright/test");

// Signs in as one of the accounts of accounts.sql, from the page displayed.
// The button does nothing until the client program has started.
async function signIn(page, name) {
  const form = page.locator(".ot-popup form").first();
  await expect(async () => {
    await page.locator(".os-sign-in-btn").click();
    await expect(form).toBeVisible({ timeout: 500 });
  }).toPass();
  await form.locator("[name=username]").fill(`${name}@ocsimap.test`);
  await form.locator("[name=password]").fill("ocsimap");
  await form.locator("[type=submit]").click();
}

module.exports = { signIn };
