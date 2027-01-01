// Accounts: the forms of Ocsigen Start work in the application.
"use strict";
const path = require("node:path");
const { test, expect } = require("@playwright/test");
const {
  signIn,
  signInHere,
  follow,
  open,
  openPopup,
} = require("./helpers");

// Opens a link that Ocsigen Start sends by email
const openLink = (page, path, key) =>
  page.goto(
    `${path}?${new URLSearchParams({
      __eliom_na__name: "action_link",
      __na_eliom_actionkey: key,
    })}`,
  );

// Fills the form of the settings, without [current] if it is not asked
async function changePassword(page, password, current) {
  const form = page.locator("form", {
    has: page.getByPlaceholder("Nouveau mot de passe"),
  });
  const currentField = form.getByPlaceholder("Mot de passe actuel");
  if (current === undefined) await expect(currentField).toHaveCount(0);
  else await currentField.fill(current);
  await form.getByPlaceholder("Nouveau mot de passe").fill(password);
  await form.getByPlaceholder("Retapez votre mot de passe").fill(password);
  await form.getByRole("button", { name: "Changer le mot de passe" }).click();
}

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

test("change the picture of the user", async ({ page }, { project }) => {
  await signIn(page, project.name);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  const form = page.locator(".ocsimap-avatar-form");
  const former = await form.locator(".ocsimap-avatar").getAttribute("src");
  const choose = (file) => form.locator("input[type=file]").setInputFiles(file);
  await choose(__filename);
  await expect(page.locator("#os-msg")).toContainText("ne peut pas être lue");
  await choose(path.join(__dirname, "turned.jpg"));
  const popup = page.locator(".ot-popup");
  const frame = await popup.locator(".ot-pup-crop-container").boundingBox();
  expect(frame).toEqual(await popup.locator("img").boundingBox());
  await popup.getByRole("button", { name: "Enregistrer" }).click();
  await expect(popup).toHaveCount(0);
  const picture = form.locator("img.ocsimap-avatar");
  await expect(picture).not.toHaveAttribute("src", former ?? "");
  const src = await picture.evaluate((image) => image.src);
  await follow(page, "/");
  const shown = page.locator(".ocsimap-account img");
  await expect(shown).toHaveJSProperty("src", src);
});

test("the current password protects the account", async ({ page, browser }, {
  project,
}) => {
  test.slow(); // Two windows, each with its map
  const account = `owner-${project.name}`;
  const message = page.locator("#os-msg");
  await signIn(page, account);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  const other = await (await browser.newContext()).newPage();
  await signIn(other, account);
  await expect(other.locator(".os-sign-in-btn")).toHaveCount(0);

  const addEmail = async (email, password) => {
    const form = page.locator("form", {
      has: page.getByPlaceholder("Adresse e-mail"),
    });
    await form.getByPlaceholder("Adresse e-mail").fill(email);
    await form.getByPlaceholder("Mot de passe actuel").fill(password);
    await form.getByRole("button", { name: "Ajouter" }).click();
  };
  const email = `second-${account}@ocsimap.test`;
  await addEmail(email, "wrong");
  await expect(message).toContainText("Mauvais mot de passe");
  await expect(page.getByText(email)).toHaveCount(0);
  await addEmail(email, "ocsimap");
  await expect(page.getByText(email)).toBeVisible();

  await changePassword(page, "changed", "wrong");
  await expect(message).toContainText("Mauvais mot de passe");
  await open(other, "/settings");
  await expect(other.getByPlaceholder("Nouveau mot de passe")).toBeVisible();
  await changePassword(page, "changed", "ocsimap");
  await expect(message).toContainText("Votre mot de passe a été modifié.");

  // The other sessions are closed, and the former password is refused.
  await expect(other.locator(".os-sign-in-btn")).not.toHaveCount(0);
  await signInHere(other, account);
  await expect(other.locator("#os-msg")).toContainText("Wrong password");
  await page.reload();
  await expect(page.getByPlaceholder("Nouveau mot de passe")).toBeVisible();
  await other.context().close();
});

test("choose a new password after the former one is forgotten", async ({
  page,
}, { project }) => {
  const account = `forgetful-${project.name}`;
  const message = page.locator("#os-msg");
  const forgotten = page.getByRole("button", { name: "Mot de passe oublié" });
  await openLink(page, "/settings", account);
  await expect(page.getByPlaceholder("Nouveau mot de passe")).toBeVisible();
  await expect(forgotten).toHaveCount(0);
  await changePassword(page, "found");
  await expect(message).toContainText("Votre mot de passe a été modifié.");
  await expect(forgotten).toBeVisible();

  // The next link goes to the new main address.
  await page.getByRole("button", { name: "Définir comme e-mail" }).click();
  const name = `Supprimer l’adresse ${account}@ocsimap.test`;
  const popup = await openPopup(
    page,
    page.getByRole("button", { name, exact: true }),
  );
  await popup.locator(".ot-popup-yes").click();
  await expect(page.getByText(`${account}@ocsimap.test`)).toHaveCount(1);
  await forgotten.click();
  await expect(message).toContainText("An email was sent to this address");
});

test("delete an account", async ({ page, browser }, { project }) => {
  test.slow(); // Three windows, each with its map
  const account = `leaver-${project.name}`;
  await signIn(page, account);
  await expect(page.locator(".os-sign-in-btn")).toHaveCount(0);
  const other = await (await browser.newContext()).newPage();
  await signIn(other, account);
  await expect(other.locator(".os-sign-in-btn")).toHaveCount(0);
  const visitor = await (await browser.newContext()).newPage();
  const place = "/place/n11259580512";
  await open(visitor, place);
  const review = visitor.locator(".ocsimap-reviews li", {
    hasText: `De la part de ${account}@ocsimap.test`,
  });
  await expect(review).toBeAttached();

  const popup = page.locator(".ot-popup");
  await open(page, place);
  await openPopup(page, page.getByRole("button", { name: /mon avis/ }));
  await popup
    .locator("input[type=file]")
    .setInputFiles(path.join(__dirname, "turned.jpg"));
  await popup.getByRole("button", { name: "Publier" }).click();
  const photo = visitor.getByRole("img", {
    name: `Photo de Alix ${account}`,
    exact: true,
  });
  await expect(photo).toBeAttached();
  const url = await photo.evaluate((image) => image.src);

  await open(page, "/settings");
  const name = "Supprimer mon compte";
  await openPopup(page, page.getByRole("button", { name }));
  const password = popup.getByPlaceholder("Votre mot de passe");
  await password.fill("wrong");
  await password.press("Enter");
  await expect(popup.getByRole("alert")).toHaveText("Mauvais mot de passe");
  await password.fill("ocsimap");
  await password.press("Enter");

  // Every session is closed, and the account does not exist any more.
  await expect(page.getByRole("link", { name: "Se connecter" })).toBeVisible();
  await expect(other.locator(".os-sign-in-btn")).not.toHaveCount(0);
  await signIn(page, account);
  await expect(page.locator("#os-msg")).toContainText("No such user");

  // The review disappears in front of those who are reading it.
  await expect(review).toHaveCount(0);
  expect((await visitor.request.get(url)).status()).toBe(404);
  await other.context().close();
  await visitor.context().close();
});

test("delete an account that has no password yet", async ({ page }, {
  project,
}) => {
  const account = `newcomer-${project.name}`;
  await openLink(page, "/", account);
  await expect(page).toHaveTitle("Bienvenue ! · Ocsimap");
  const name = "Supprimer mon compte";
  const popup = await openPopup(page, page.getByRole("button", { name }));
  await expect(popup).toContainText("Supprimer votre compte, vos listes");
  await popup.locator(".ot-popup-yes").click();

  await expect(page.getByRole("link", { name: "Se connecter" })).toBeVisible();
  await signIn(page, account);
  await expect(page.locator("#os-msg")).toContainText("No such user");
});
