// The places that a user saves. The tests run at the same time with the same
// account: each of them has its own list.
"use strict";
const { test, expect } = require("@playwright/test");
const { open, signInHere, signIn, touchMap } = require("./helpers");

const cluny = "/place/w56640163";

// A radio button is hidden under its drawing.
const choose = (page, name) =>
  page.locator("label", { has: page.getByRole("radio", { name }) }).click();

test("save a place in a new list, then delete the list", async ({ page }, {
  project,
}) => {
  const name = `Balade ${project.name} ${Date.now()}`;
  const popup = page.locator(".ot-popup");

  // A visitor signs in, then finds again what they were doing.
  await open(page, cluny);
  await expect(async () => {
    await page.getByRole("button", { name: "Enregistrer" }).click();
    await expect(popup).toBeVisible({ timeout: 500 });
  }).toPass();
  await signInHere(page, "nadia");
  await expect(popup.last()).toContainText("Enregistrer dans");

  await popup.getByRole("button", { name: "Nouvelle liste" }).click();
  await popup.getByPlaceholder("Nom de la liste").fill(name);
  await choose(page, "Vélo");
  await choose(page, "Vert");
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(page.getByRole("button", { name: "Enregistré" })).toBeVisible();

  await open(page, "/saved");
  await page.getByRole("link", { name }).click();
  await expect(page).toHaveTitle(`${name} · Ocsimap`);
  await expect(page.locator(".ocsimap-panel")).toContainText("Musée de Cluny");
  await expect(page.locator(".ocsimap-marker")).toHaveCount(1);

  // The name of another list is refused.
  await page.getByRole("button", { name: "Modifier" }).click();
  await popup.getByPlaceholder("Nom de la liste").fill("Favoris");
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(popup.getByRole("alert")).toBeVisible();
  await popup.getByPlaceholder("Nom de la liste").fill(`${name} bis`);
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(page).toHaveTitle(`${name} bis · Ocsimap`);

  await page.getByRole("button", { name: "Supprimer" }).click();
  await popup.getByRole("button", { name: "Supprimer" }).click();
  await expect(page).toHaveTitle("Mes lieux · Ocsimap");
  await expect(page.getByRole("link", { name })).toHaveCount(0);
});

test("take a place out of a list", async ({ page }, { project }) => {
  const name = `Musées ${project.name} ${Date.now()}`;
  const popup = page.locator(".ot-popup");
  await signIn(page, "nadia");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, "/saved");
  await expect(async () => {
    await page.getByRole("button", { name: "Nouvelle liste" }).click();
    await expect(popup).toBeVisible({ timeout: 500 });
  }).toPass();
  await popup.getByPlaceholder("Nom de la liste").fill(name);
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(page.getByText("Cette liste est vide.")).toBeVisible();
  const list = new URL(page.url()).pathname;

  for (const [isSaved, count] of [
    [true, 1],
    [false, 0],
  ]) {
    await open(page, cluny);
    await expect(async () => {
      await page.getByRole("button", { name: /^Enregistr/ }).click();
      await expect(popup).toBeVisible({ timeout: 500 });
    }).toPass();
    const saved = page.waitForResponse(
      (response) => response.request().method() === "POST" && response.ok(),
    );
    await popup.getByLabel(name).setChecked(isSaved);
    await saved;
    await open(page, list);
    await expect(page.locator(".ocsimap-marker")).toHaveCount(count);
  }

  await page.getByRole("button", { name: "Supprimer" }).click();
  await popup.getByRole("button", { name: "Supprimer" }).click();
  await expect(page).toHaveTitle("Mes lieux · Ocsimap");
});

test("the lists are private", async ({ page }) => {
  await open(page, "/saved");
  await expect(page.locator(".os-sign-in-btn")).toBeVisible();
  await signIn(page, "nadia");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  const answer = await page.goto("/list/0");
  expect(answer.status()).toBe(404);
});

test("give an address, then delete it", async ({ page }, { project }) => {
  // Each project has its own address.
  const [kind, name] =
    project.name === "chromium" ? ["home", "Domicile"] : ["work", "Travail"];
  const row = page.getByRole("link", { name: new RegExp(`^${name}`) });
  await signIn(page, "nadia");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);

  await open(page, `/address/${kind}`);
  const field = page.locator(".ocsimap-search input");
  await expect(async () => {
    await field.fill("12 rue de la harpe paris");
    await expect(page.locator(".ot-autocomplete-item").first()).toBeVisible({
      timeout: 2000,
    });
  }).toPass();
  await page.locator(".ot-autocomplete-item").first().click();
  await page.waitForURL("**/saved");
  await expect(row).toContainText("12 rue de la Harpe, 75005 Paris");

  await row.click();
  await page.waitForURL(`**/address/${kind}`);
  await touchMap(page);
  await page.waitForURL("**/saved");
  await expect(row).not.toContainText("rue de la Harpe, 75005");

  await row.click();
  await page.getByRole("button", { name: "Supprimer" }).click();
  await page.waitForURL("**/saved");
  await expect(row).toContainText("Donner l’adresse");
});

test("the first page leads home", async ({ page }) => {
  await signIn(page, "camille");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, "/");
  await page.getByRole("link", { name: "Domicile" }).click();
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Domicile");
  await expect(page).toHaveURL(/from=here/);
});
