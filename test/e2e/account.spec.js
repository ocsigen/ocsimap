// Accounts: the forms of Ocsigen Start work in the application.
"use strict";
const { test, expect } = require("@playwright/test");
const { signIn, follow, open } = require("./helpers");

// A radio button is hidden under its drawing.
const choose = (page, name) =>
  page.locator("label", { has: page.getByRole("radio", { name }) }).click();

test("sign in", async ({ page }) => {
  const account = page.getByRole("link", { name: "Louise Garnier" });
  await page.goto("/");
  await expect(account).toHaveCount(0);
  await signIn(page, "louise");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await follow(page, "/");
  await expect(account).toBeVisible();
});

test("a new account must give its name", async ({ page }) => {
  await signIn(page, "new");
  await expect(page).toHaveTitle("Bienvenue ! · Ocsimap");
  await expect(page.getByPlaceholder("Votre prénom")).toBeVisible();
});

test("the theme and the travel mode are remembered", async ({ page }, {
  project,
}) => {
  const html = page.locator("html");
  const settings = async () => {
    await open(page, "/settings");
    await expect(page.getByRole("heading", { name: "Thème" })).toBeVisible();
  };
  // Each choice is saved by a request.
  const save = (name) =>
    Promise.all([
      page.waitForResponse((answer) => answer.request().method() === "POST"),
      choose(page, name),
    ]);
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await settings();
  await save("Sombre");
  await expect(html).toHaveAttribute("data-theme", "dark");
  await save("À vélo");

  await open(page, "/dir?from=48.85021%2C2.34498&to=w56640163");
  await expect(html).toHaveAttribute("data-theme", "dark");
  await expect(page.getByRole("radio", { name: /^À vélo/ })).toBeChecked();

  await settings();
  await save("Automatique");
  await save("À pied");
  await page.reload();
  await expect(html).toHaveAttribute("data-theme", "system");
  await expect(page.getByRole("radio", { name: "À pied" })).toBeChecked();
});

test("the settings lead to the addresses", async ({ page }) => {
  await signIn(page, "louise");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, "/settings");
  await page.getByRole("link", { name: /^Domicile 24 rue/ }).click();
  await expect(page).toHaveTitle("Où habitez-vous ? · Ocsimap");
});

test("change the language", async ({ page }) => {
  await signIn(page, "nadia");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await choose(page, "English");
  await expect(page).toHaveTitle("Settings · Ocsimap");
  await choose(page, "Français");
  await expect(page).toHaveTitle("Paramètres · Ocsimap");
});

test("download the data of the user", async ({ page }) => {
  expect((await page.request.get("/export")).status()).toBe(404);
  await signIn(page, "louise");
  const link = page.getByRole("link", { name: "Télécharger mes données" });
  await expect(link).toHaveAttribute("download", "ocsimap.json");
  const answer = await page.request.get(await link.getAttribute("href"));
  expect(await answer.json()).toMatchObject({
    first_name: "Louise",
    emails: ["louise@ocsimap.test"],
    addresses: [{ kind: "home" }, { kind: "work" }],
  });
});
