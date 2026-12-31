// Accounts: the forms of Ocsigen Start work in the application.
"use strict";
const { test, expect } = require("@playwright/test");
const { signIn } = require("./helpers");

test("sign in", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByText("Camille Moreau")).toHaveCount(0);
  await signIn(page, "camille");
  // Attached only: the narrow layout shows the avatar without the name
  await expect(page.getByText("Camille Moreau").first()).toBeAttached();
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
});
