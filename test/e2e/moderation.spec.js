// Reports of reviews, and what a moderator does with them
"use strict";
const { test, expect } = require("@playwright/test");
const { follow, open, openPopup, signIn, signInHere } = require("./helpers");

// Where each tester writes the reviews that are reported to Nadia
const museum = "/place/w55503397";

const signInAs = async (browser, name) => {
  const page = await browser.newPage();
  await signIn(page, name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  return page;
};

const reviewWith = (page, text) => page.locator("li", { hasText: text });
const reportButton = (review) =>
  review.getByRole("button", { name: "Signaler l’avis de" });

// Signs in as the tester of this project, and writes a review
const publish = async (page, project, text) => {
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, museum);
  const write = page.getByRole("button", { name: /mon avis/ });
  const form = await openPopup(page, write);
  await form.locator("label").first().click();
  await form.getByRole("textbox").fill(text);
  await form.getByRole("button", { name: "Publier" }).click();
  await expect(reviewWith(page, text)).toBeAttached();
};

const report = async (page, text) => {
  await open(page, museum);
  const popup = await openPopup(page, reportButton(reviewWith(page, text)));
  const send = popup.getByRole("button", { name: "Signaler" });
  await send.click();
  await expect(popup.getByRole("alert")).toHaveText(
    "Choisissez d’abord une raison.",
  );
  await popup.getByRole("radio", { name: "Publicité" }).check();
  await send.click();
  await expect(page.getByText("un modérateur lira cet avis")).toBeVisible();
  await expect(popup).toHaveCount(0);
};

test("a reported review stays, or not", async ({ page, browser }, {
  project,
}) => {
  test.slow();
  const text = `À signaler (${project.name})`;
  const review = (page) => reviewWith(page, text);
  await publish(page, project, text);
  await expect(reportButton(review(page))).toHaveCount(0);

  const louise = await signInAs(browser, "louise");
  const nadia = await signInAs(browser, "nadia");
  await report(louise, text);
  await follow(nadia, "/moderation");
  await expect(review(nadia)).toContainText("Publicité ou faux avis");
  await review(nadia).getByRole("button", { name: "Garder" }).press("Enter");
  await expect(review(nadia)).toHaveCount(0);
  await nadia.reload();
  await expect(nadia.getByRole("heading", { level: 1 })).toBeVisible();
  await expect(review(nadia)).toHaveCount(0);
  await expect(review(page)).toBeAttached();

  await report(louise, text);
  await nadia.reload();
  await openPopup(
    nadia,
    review(nadia).getByRole("button", { name: "Supprimer" }),
  );
  await nadia.locator(".ot-popup-yes").click();
  await expect(review(nadia)).toHaveCount(0);
  await expect(review(page)).toHaveCount(0);
  await expect(
    page.getByRole("button", { name: "Donner mon avis" }),
  ).toBeAttached();
});

test("a report stays after the account of its author", async ({
  page,
  browser,
}, { project }) => {
  test.slow();
  const text = `Signalé avant un départ (${project.name})`;
  await publish(page, project, text);
  const reporter = await signInAs(browser, `reporter-${project.name}`);
  await report(reporter, text);

  await open(reporter, "/settings");
  const name = "Supprimer mon compte";
  const popup = await openPopup(
    reporter,
    reporter.getByRole("button", { name }),
  );
  const password = popup.getByPlaceholder("Votre mot de passe");
  await password.fill("ocsimap");
  await password.press("Enter");
  await expect(
    reporter.getByRole("link", { name: "Se connecter" }),
  ).toBeVisible();

  const nadia = await signInAs(browser, "nadia");
  await follow(nadia, "/moderation");
  await expect(reviewWith(nadia, text)).toBeAttached();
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
