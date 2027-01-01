// Accounts: the forms of Ocsigen Start work in the application.
"use strict";
const { test, expect } = require("@playwright/test");
const { signIn, follow } = require("./helpers");

test("sign in", async ({ page }) => {
  const account = page.getByRole("link", { name: "Camille Moreau" });
  await page.goto("/");
  await expect(account).toHaveCount(0);
  await signIn(page, "camille");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await follow(page, "/");
  await expect(account).toBeVisible();
});

test("a new account must give its name", async ({ page }) => {
  await signIn(page, "new");
  await expect(page).toHaveTitle("Bienvenue ! · Ocsimap");
  await expect(page.getByPlaceholder("Votre prénom")).toBeVisible();
});
