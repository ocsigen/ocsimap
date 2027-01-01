// The reviews of a place. Those of this museum are in accounts.sql.
"use strict";
const { test, expect } = require("@playwright/test");
const {
  open,
  openPopup,
  raisePanel,
  signIn,
  signInHere,
} = require("./helpers");

const museum = "/place/w56640163";
// The tests write their reviews there.
const otherMuseum = "/place/w17954721";

test("the last reviews come first, then the others", async ({ page }) => {
  await open(page, museum);
  const reviews = page.locator(".ocsimap-reviews li");
  await expect(reviews.first()).toContainText("Inès Faure");
  await expect(reviews.first()).toContainText("hier");
  await expect(
    reviews.first().getByRole("img", { name: "5 étoiles sur 5" }),
  ).toBeVisible();
  await raisePanel(page);
  await expect(async () => {
    await reviews.last().scrollIntoViewIfNeeded();
    await expect(reviews).toHaveCount(12, { timeout: 500 });
  }).toPass();
  await expect(reviews.last()).toContainText("il y a 2 ans");
});

test("a place without a review", async ({ page }) => {
  await open(page, "/place/w1138633809");
  await expect(page.getByText("Pas encore d’avis.")).toBeVisible();
});

const star = (popup, name) =>
  popup.getByRole("radio", { name }).locator("xpath=ancestor::label");
const publish = (popup) => popup.getByRole("button", { name: "Publier" });

test("write a review, change it and delete it", async ({ page }, {
  project,
}) => {
  const mine = (text) =>
    page.locator(".ocsimap-reviews li", {
      hasText: `${text}(${project.name})`,
    });
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, otherMuseum);

  const write = page.getByRole("button", { name: "Donner mon avis" });
  const popup = await openPopup(page, write);
  await popup.getByRole("textbox").fill(`Calme (${project.name})`);
  await publish(popup).click();
  const refusal = popup.getByRole("alert");
  await expect(refusal).toHaveText("Choisissez d’abord une note.");
  await star(popup, "4 étoiles sur 5").click();
  await publish(popup).click();
  await expect(popup).toHaveCount(0);
  await expect(mine("Calme ")).toContainText("Sacha Petit");
  await expect(mine("Calme ")).toContainText("aujourd’hui");

  // It is still there in the next page.
  await page.reload();
  const change = page.getByRole("button", { name: "Modifier mon avis" });
  await openPopup(page, change);
  const rating = popup.getByRole("radio", { name: "4 étoiles sur 5" });
  await expect(rating).toBeChecked();
  await popup.getByRole("textbox").fill(`Bruyant (${project.name})`);
  await star(popup, "1 étoile sur 5").click();
  await publish(popup).click();
  await expect(mine("Calme ")).toHaveCount(0);
  await expect(
    mine("Bruyant ").getByRole("img", { name: "1 étoile sur 5" }),
  ).toBeAttached();

  await openPopup(page, change);
  await popup.getByRole("button", { name: "Supprimer mon avis" }).click();
  await page.getByRole("button", { name: "Supprimer", exact: true }).click();
  await expect(mine("")).toHaveCount(0);
  await expect(write).toBeAttached();
});

test("a visitor signs in, then writes the review", async ({ page }, {
  project,
}) => {
  await open(page, otherMuseum);
  const write = page.getByRole("button", { name: "Donner mon avis" });
  const popup = await openPopup(page, write);
  await expect(popup).toContainText("Connectez-vous pour donner votre avis.");
  await signInHere(page, project.name);
  await expect(page.getByText("signé Sacha Petit.")).toBeVisible();
});

test("somebody without a name cannot write a review", async ({ page }) => {
  await open(page, otherMuseum);
  const write = page.getByRole("button", { name: "Donner mon avis" });
  await openPopup(page, write);
  await signInHere(page, "new");
  await expect(page.getByPlaceholder("Votre prénom")).toBeVisible();
  await expect(page.locator(".ot-popup")).toHaveCount(0);
});
