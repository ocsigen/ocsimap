// The reviews of a place. Those of this museum are in accounts.sql.
"use strict";
const path = require("node:path");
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
  const text = popup.getByRole("textbox");
  // The field limits what one types, and the server what it receives.
  await text.evaluate((field) => field.removeAttribute("maxlength"));
  await text.fill("a".repeat(2001));
  await publish(popup).click();
  const refusal = popup.getByRole("alert");
  await expect(refusal).toHaveText("Choisissez d’abord une note.");
  await star(popup, "4 étoiles sur 5").click();
  await publish(popup).click();
  await expect(refusal).toContainText("Votre avis est trop long");
  await text.fill(`Calme (${project.name})`);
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

test("the form shows what was written in another tab", async ({ page }, {
  project,
}) => {
  const text = `Deux onglets (${project.name})`;
  const write = (page) => page.getByRole("button", { name: /mon avis/ });
  const publishText = async (page, text) => {
    const popup = await openPopup(page, write(page));
    await star(popup, "3 étoiles sur 5").click();
    await popup.getByRole("textbox").fill(text);
    await publish(popup).click();
    await expect(popup).toHaveCount(0);
  };
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, otherMuseum);
  await publishText(page, "Premier onglet");
  const other = await page.context().newPage();
  await open(other, otherMuseum);
  await publishText(other, text);

  await expect(
    page.locator(".ocsimap-reviews li", { hasText: text }),
  ).toHaveCount(1);
  const popup = await openPopup(page, write(page));
  await expect(popup.getByRole("textbox")).toHaveValue(text);
});

test("somebody without a name cannot write a review", async ({ page }) => {
  await open(page, otherMuseum);
  const write = page.getByRole("button", { name: "Donner mon avis" });
  await openPopup(page, write);
  await signInHere(page, "new");
  await expect(page.getByPlaceholder("Votre prénom")).toBeVisible();
  await expect(page.locator(".ot-popup")).toHaveCount(0);
});

test("the others see a review at once", async ({ page, browser }, {
  project,
}) => {
  const visitor = await browser.newPage();
  await open(visitor, otherMuseum);
  const text = `En direct (${project.name})`;
  const seen = visitor.locator(".ocsimap-reviews li", { hasText: text });
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, otherMuseum);

  const write = page.getByRole("button", { name: /mon avis/ });
  const popup = await openPopup(page, write);
  await popup.getByRole("textbox").fill(text);
  await star(popup, "5 étoiles sur 5").click();
  await publish(popup).click();
  await expect(seen).toContainText("Sacha Petit");
  await expect(visitor.locator(".ocsimap-cap p")).toContainText("avis");

  await openPopup(page, write);
  await popup.getByRole("button", { name: "Supprimer mon avis" }).click();
  await page.getByRole("button", { name: "Supprimer", exact: true }).click();
  await expect(seen).toHaveCount(0);
});

test("photos join a review, and the page of the place", async ({
  page,
  browser,
}, { project }) => {
  test.slow(); // Two windows, each with its map
  const visitor = await browser.newPage();
  await open(visitor, otherMuseum);
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  await open(page, otherMuseum);

  const write = page.getByRole("button", { name: /mon avis/ });
  const popup = await openPopup(page, write);
  await star(popup, "5 étoiles sur 5").click();
  // The camera was turned, and wrote that in the picture, with a secret.
  const turned = path.join(__dirname, "turned.jpg");
  const png = (contents, encoding) => ({
    name: "a.png",
    mimeType: "image/png",
    buffer: Buffer.from(contents, encoding),
  });
  // The browser shows it, but the server does not accept this format.
  const gif = png(
    "R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7",
    "base64",
  );
  const files = popup.locator("input[type=file]");
  await files.setInputFiles(turned);
  await expect(popup.getByRole("img", { name: "turned.jpg" })).toBeVisible();
  await files.setInputFiles(png("text"));
  await expect(page.locator("#os-msg")).toContainText("ne peut pas être lue");
  await expect(popup.locator("form li")).toHaveCount(1);
  await files.setInputFiles(gif);
  await expect(popup.locator("form li")).toHaveCount(2);
  await publish(popup).click();
  await expect(
    page.getByText("des photos n’ont pas pu être ajoutées"),
  ).toBeVisible();

  const photo = (page) => page.locator(".ocsimap-photos img").first();
  for (const seenBy of [page, visitor])
    await expect(photo(seenBy)).toHaveAttribute("alt", "Photo de Sacha Petit");
  const url = await photo(page).evaluate((image) => image.src);
  const size = await photo(page).evaluate(async (image) => {
    image.loading = "eager";
    await image.decode();
    return [image.naturalWidth, image.naturalHeight];
  });
  expect(size).toEqual([200, 400]);
  const sent = await (await page.request.get(url)).body();
  expect(sent.includes("SECRET")).toBe(false);

  await openPopup(page, page.locator(".ocsimap-photos button").first());
  await expect(popup.locator(".ot-active figcaption")).toHaveText(
    "Sacha Petit",
  );
  await popup.locator(".ot-popup-close").click();
  await expect(popup).toHaveCount(0);

  await openPopup(page, write);
  await popup.getByRole("button", { name: "Retirer la photo 1" }).click();
  await publish(popup).click();
  await expect(popup).toHaveCount(0);
  await expect
    .poll(async () => (await page.request.get(url)).status())
    .toBe(404);
});
