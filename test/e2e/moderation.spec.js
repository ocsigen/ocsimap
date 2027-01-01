// Reports of reviews, and what a moderator does with them
"use strict";
const { test, expect } = require("@playwright/test");
const { follow, open, openPopup, signIn, signInHere } = require("./helpers");

// Where each tester writes a review that Louise reports to Nadia
const museum = "/place/w55503397";

const signInAs = async (browser, name) => {
  const page = await browser.newPage();
  await signIn(page, name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  return page;
};

test("a reported review stays, or not", async ({ page, browser }, {
  project,
}) => {
  test.slow();
  const text = `À signaler (${project.name})`;
  const review = (page) => page.locator("li", { hasText: text });
  const reportReview = (page) =>
    review(page).getByRole("button", { name: "Signaler l’avis de" });

  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, museum);
  const write = page.getByRole("button", { name: "Donner mon avis" });
  const form = await openPopup(page, write);
  await form.locator("label").first().click();
  await form.getByRole("textbox").fill(text);
  await form.getByRole("button", { name: "Publier" }).click();
  await expect(review(page)).toBeAttached();
  await expect(reportReview(page)).toHaveCount(0);

  const louise = await signInAs(browser, "louise");
  const nadia = await signInAs(browser, "nadia");
  const report = async () => {
    await open(louise, museum);
    const popup = await openPopup(louise, reportReview(louise));
    const send = popup.getByRole("button", { name: "Signaler" });
    await send.click();
    await expect(popup.getByRole("alert")).toHaveText(
      "Choisissez d’abord une raison.",
    );
    await popup.getByRole("radio", { name: "Publicité" }).check();
    await send.click();
    await expect(louise.getByText("un modérateur lira cet avis")).toBeVisible();
    await expect(popup).toHaveCount(0);
  };

  await report();
  await follow(nadia, "/moderation");
  await expect(review(nadia)).toContainText("Publicité ou faux avis");
  await review(nadia).getByRole("button", { name: "Garder" }).press("Enter");
  await expect(review(nadia)).toHaveCount(0);
  await nadia.reload();
  await expect(nadia.getByRole("heading", { level: 1 })).toBeVisible();
  await expect(review(nadia)).toHaveCount(0);
  await expect(review(page)).toBeAttached();

  await report();
  await nadia.reload();
  await openPopup(
    nadia,
    review(nadia).getByRole("button", { name: "Supprimer" }),
  );
  await nadia.locator(".ot-popup-yes").click();
  await expect(review(nadia)).toHaveCount(0);
  await expect(review(page)).toHaveCount(0);
  await expect(write).toBeAttached();
});

test("the others do not see the reports", async ({ page }) => {
  const visit = await page.goto("/moderation");
  expect(visit.status()).toBe(403);
  await signIn(page, "louise");
  await expect(page.getByText("Se déconnecter")).toBeVisible();
  await expect(page.getByText("Avis signalés")).toHaveCount(0);
  const answer = await page.goto("/moderation");
  expect(answer.status()).toBe(403);
  await expect(page.getByText("Vous n’avez pas accès")).toBeVisible();
});

test("a visitor signs in to report a review", async ({ page }, { project }) => {
  await open(page, "/place/w56640163");
  const report = page.getByRole("button", { name: "Signaler l’avis de Inès" });
  const popup = await openPopup(page, report);
  await expect(popup).toContainText("Connectez-vous pour signaler un avis.");
  await signInHere(page, project.name);
  await openPopup(page, report);
  await expect(popup).toContainText("Un modérateur lira cet avis");
});
