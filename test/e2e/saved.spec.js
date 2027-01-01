// The places that a user saves: lists and addresses.
"use strict";
const { test, expect } = require("@playwright/test");
const {
  open,
  signInHere,
  openPopup,
  signIn,
  touchMap,
  raisePanel,
} = require("./helpers");

const cluny = "/place/w56640163";

// A radio button is hidden under its drawing.
const choose = (page, name) =>
  page.locator("label", { has: page.getByRole("radio", { name }) }).click();

test("save a place in a new list, then delete the list", async ({ page }, {
  project,
}) => {
  const name = `Balade ${Date.now()}`;
  const popup = page.locator(".ot-popup");

  // A visitor signs in, then finds again what they were doing.
  await open(page, cluny);
  await openPopup(page, page.getByRole("button", { name: "Enregistrer" }));
  await signInHere(page, project.name);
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
  const name = `Musées ${Date.now()}`;
  const popup = page.locator(".ot-popup");
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, "/saved");
  await openPopup(page, page.getByRole("button", { name: "Nouvelle liste" }));
  await popup.getByPlaceholder("Nom de la liste").fill(name);
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(page.getByText("Cette liste est vide.")).toBeVisible();
  const list = new URL(page.url()).pathname;

  for (const [isSaved, count] of [
    [true, 1],
    [false, 0],
  ]) {
    await open(page, cluny);
    await openPopup(page, page.getByRole("button", { name: /^Enregistr/ }));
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

test("save an address", async ({ page }, { project }) => {
  const name = `Adresses ${Date.now()}`;
  const popup = page.locator(".ot-popup");

  // More decimals than the address of the page of this point
  await open(page, "/point/48.8506551,2.3437449");
  await openPopup(page, page.getByRole("button", { name: "Enregistrer" }));
  await signInHere(page, project.name);
  await expect(popup.last()).toContainText("Enregistrer dans");
  await popup.getByRole("button", { name: "Nouvelle liste" }).click();
  await popup.getByPlaceholder("Nom de la liste").fill(name);
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(page.getByRole("button", { name: "Enregistré" })).toBeVisible();

  await open(page, "/saved");
  await raisePanel(page);
  await page.getByRole("link", { name }).click();
  await expect(page).toHaveTitle(`${name} · Ocsimap`);
  await expect(page.locator(".ocsimap-marker")).toHaveCount(1);
  const list = new URL(page.url()).pathname;
  await page
    .locator(".ocsimap-panel")
    .getByRole("link", { name: /Sommerard/ })
    .click();
  await page.waitForURL(/\/point\//);
  await page.reload();
  await expect(page.getByRole("button", { name: "Enregistré" })).toBeVisible();

  await open(page, list);
  await page.getByRole("button", { name: "Supprimer" }).click();
  await popup.getByRole("button", { name: "Supprimer" }).click();
  await expect(page).toHaveTitle("Mes lieux · Ocsimap");
});

test("give a name to an address", async ({ page, browser }, { project }) => {
  const point = "/point/48.85066,2.34374";
  const popup = page.locator(".ot-popup");
  const title = page.getByRole("heading", { level: 1 });
  const rename = page.getByRole("button", { name: "Nommer" });
  const setSaved = async (list, isSaved) => {
    await openPopup(page, page.getByRole("button", { name: /^Enregistr/ }));
    const saved = page.waitForResponse(
      (response) => response.request().method() === "POST" && response.ok(),
    );
    await popup.getByLabel(list).setChecked(isSaved);
    await saved;
    await popup.getByRole("button", { name: "Fermer" }).click();
  };
  const giveName = async (name) => {
    await openPopup(page, rename);
    await popup.getByPlaceholder("Nom de ce repère").fill(name);
    await popup.getByRole("button", { name: "Enregistrer" }).click();
  };
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);

  await open(page, point);
  await expect(rename).toBeHidden();
  await setSaved("Favoris", true);
  await giveName(" Chez Camille ");
  await expect(title).toHaveText("Chez Camille");
  await expect(page).toHaveTitle("Chez Camille · Ocsimap");
  await expect(page.locator(".ocsimap-marker")).toContainText("Chez Camille");

  // Nobody else sees it.
  const visitor = await (await browser.newContext()).newPage();
  await open(visitor, point);
  await expect(visitor.getByRole("heading", { level: 1 })).toHaveText("Repère");
  await visitor.context().close();

  // It stays when the point moves to another list.
  await setSaved("Favoris", false);
  await expect(rename).toBeVisible();
  await setSaved("À visiter", true);
  await open(page, "/saved");
  await raisePanel(page);
  await expect(page.getByRole("link", { name: /^Favoris/ })).toContainText(
    "0 lieu",
  );
  await page.getByRole("link", { name: /^À visiter/ }).click();
  const saved = page.locator(".ocsimap-panel").getByRole("link", {
    name: /Chez Camille.*Sommerard/,
  });
  await saved.click();
  const { lists, named_points } = await (
    await page.request.get("/export")
  ).json();
  const position = { longitude: 2.34374, latitude: 48.85066 };
  expect(named_points).toEqual([{ name: "Chez Camille", ...position }]);
  expect(lists.flatMap((list) => list.points)).toEqual([position]);

  // Without a name, it is an address again.
  await giveName("");
  await expect(title).toHaveText("Repère");
  await setSaved("À visiter", false);
});

test("the lists are private", async ({ page, browser }, { project }) => {
  await open(page, "/saved");
  await expect(page.locator(".os-sign-in-btn")).toBeVisible();
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);

  const other = await (await browser.newContext()).newPage();
  await signIn(other, "louise");
  await expect(other.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(other, "/saved");
  const list = await other
    .getByRole("link", { name: /^Favoris/ })
    .evaluate((link) => link.pathname);
  expect((await other.request.get(list)).status()).toBe(200);
  expect((await page.request.get(list)).status()).toBe(404);
  await other.context().close();
});

test("give an address, then delete it", async ({ page }, { project }) => {
  const row = page.getByRole("link", { name: /^Domicile/ });
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);

  await open(page, `/address/home`);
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
  await page.waitForURL(`**/address/home`);
  await touchMap(page, { below: 90 });
  await page.waitForURL("**/saved");
  await expect(row).not.toContainText("12 rue de la Harpe");

  await row.click();
  await page.getByRole("button", { name: "Supprimer" }).click();
  await page.waitForURL("**/saved");
  await expect(row).toContainText("Donner l’adresse");
});

test("the first page leads home", async ({ page }) => {
  await signIn(page, "louise");
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, "/");
  await page.getByRole("link", { name: "Domicile" }).click();
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Domicile");
  await expect(page).toHaveURL(/from=here/);
});
