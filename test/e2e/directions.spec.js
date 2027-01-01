// Itineraries: their ends, the travel modes, the routes and the shared links.
"use strict";
const { test, expect } = require("@playwright/test");
const {
  open,
  openMap,
  cameraInAddress,
  signIn,
  raisePanel,
} = require("./helpers");

const louvre = { latitude: 48.8606, longitude: 2.3376 };
const toCluny = "/dir?from=here&to=w56640163";

const summary = (page) => page.locator(".ocsimap-cap p");
const ends = (page) => page.locator(".ocsimap-stops a strong");
const mode = (page, name) => page.getByRole("radio", { name });
const routes = (page) =>
  page.getByRole("group", { name: "Trajet", exact: true }).getByRole("radio");
// The radio buttons are hidden behind their labels
const choose = (radio) => radio.locator("xpath=ancestor::label").click();
const parameter = (page, name) => new URL(page.url()).searchParams.get(name);

// There may be one, two or three
const expectRoutes = (page) => expect(routes(page).first()).toBeAttached();

// The ends and the routes
async function expectWholeWay(page) {
  const markers = page.locator(".ocsimap-marker");
  await expectRoutes(page);
  await expect(markers).toHaveCount(2 + (await routes(page).count()));
  for (const marker of await markers.all())
    await expect(marker).toBeInViewport();
}

test.use({ geolocation: louvre, permissions: ["geolocation"] });

test("the way to a place compares the travel modes", async ({ page }) => {
  await openMap(page, "/place/w56640163");
  await page.getByRole("link", { name: "Y aller" }).click();
  await expect(ends(page)).toHaveText(["Ma position", "Musée de Cluny"]);
  await expect(summary(page)).toHaveText(/km · arrivée vers/);
  for (const name of ["À pied", "À vélo", "En voiture"])
    await expect(mode(page, new RegExp(`${name} \\d+ min`))).toBeAttached();
  await expect(mode(page, /À pied/)).toBeChecked();
  await expectRoutes(page);
});

test("the mode and its settings are in the address", async ({ page }) => {
  await open(page, toCluny);
  await expect(page.getByText("Tranquille")).toBeHidden();
  await choose(mode(page, /À vélo/));
  await choose(mode(page, "Tranquille"));
  await expect.poll(() => parameter(page, "mode")).toBe("cycling-quiet");
  await expectRoutes(page);
  await page.reload();
  await expect(mode(page, "Tranquille")).toBeChecked();
  await expectRoutes(page);
  await page.getByRole("link", { name: "Inverser" }).click();
  await expect(ends(page)).toHaveText(["Musée de Cluny", "Ma position"]);
  expect(parameter(page, "mode")).toBe("cycling-quiet");
});

test("the list and the map choose the same route", async ({ page }) => {
  await page.clock.setFixedTime(new Date()); // The summary says the arrival
  await open(page, toCluny);
  await expect(routes(page).first()).toBeChecked();
  const before = await summary(page).textContent();
  await choose(routes(page).nth(1));
  await expect(summary(page)).not.toHaveText(before);
  const alternatives = page.locator(
    ".ocsimap-marker:has(.ocsimap-colour-alternative)",
  );
  await expect(alternatives).toHaveCount((await routes(page).count()) - 1);
  await alternatives.first().click();
  await expect(routes(page).first()).toBeChecked();
  await expect(summary(page)).toHaveText(before);
});

test("the missing end comes from a search or from the map", async ({
  page,
}) => {
  await open(page, "/dir");
  await expect(page).toHaveTitle("Où allez-vous ? · Ocsimap");
  await page.getByRole("combobox").fill("musée de cluny");
  // On a phone, the panel leaves room for the keyboard
  const top = async () =>
    (await page.locator(".ocsimap-panel").boundingBox()).y;
  await expect.poll(top).toBeLessThan(50);
  await page.getByRole("option", { name: "Musée de Cluny" }).first().click();
  await expect(page).toHaveTitle("D’où partez-vous ? · Ocsimap");
  const { width } = page.viewportSize();
  await page.mouse.click(width - 60, 200);
  await expect(page).toHaveTitle("Itinéraire · Ocsimap");
  expect(parameter(page, "from")).toMatch(/^48\.\d+,2\.\d+$/);
  await expectRoutes(page);
  await page.goBack();
  await expect(page).toHaveTitle("D’où partez-vous ? · Ocsimap");
});

test("the map shows the whole way, then stays as it was left", async ({
  page,
}) => {
  for (const path of [toCluny, "/dir?from=48.84%2C2.32&to=48.87%2C2.37"]) {
    await open(page, path);
    await expectWholeWay(page);
  }
  const left = page
    .url()
    .replace(/(ocsimap-at\.at=).*/, "$148.85%2C2.35%2C15.0");
  await page.goto(left);
  await expectRoutes(page);
  await page.waitForTimeout(500);
  expect(await cameraInAddress(page)).toBe("48.85000,2.35000,15.0");
});

test("the map shows the whole way from a position known at once", async ({
  page,
}) => {
  await page.addInitScript((coords) => {
    Geolocation.prototype.getCurrentPosition = (found) => found({ coords });
  }, louvre);
  await open(page, toCluny);
  await expectWholeWay(page);
  await page.getByRole("link", { name: "Inverser" }).click();
  await expect(ends(page)).toHaveText(["Musée de Cluny", "Ma position"]);
  await expectWholeWay(page);
});

test("the next page does not say where the map still is", async ({ page }) => {
  await open(page, "/dir?from=w56640163&to=here");
  await expectRoutes(page);
  await page.getByRole("link", { name: "Retour" }).click();
  await expect(page).toHaveTitle("Explorer · Ocsimap");
  await page.waitForTimeout(1000);
  expect(await cameraInAddress(page)).toBeNull();
});

test("leaving the page forgets the position", async ({ page }) => {
  // A device that takes its time
  await page.addInitScript(() => {
    const ask = Geolocation.prototype.getCurrentPosition;
    Geolocation.prototype.getCurrentPosition = function (...args) {
      setTimeout(() => ask.apply(this, args), 1500);
    };
  });
  await open(page, toCluny);
  const markers = page.locator(".ocsimap-marker");
  await expect(markers).toHaveCount(1);
  await page.locator(".ocsimap-stops a").first().click();
  await expect(page).toHaveTitle("D’où partez-vous ? · Ocsimap");
  await expect(markers).toHaveCount(0);
  await page.waitForTimeout(2000);
  await expect(markers).toHaveCount(0);
});

test("a position that is not precise can be replaced", async ({
  page,
  context,
}) => {
  await context.setGeolocation({ ...louvre, accuracy: 5000 });
  await open(page, toCluny);
  await expect(
    page.getByText("Votre position n’est connue qu’à 5 km près."),
  ).toBeVisible();
  await page.locator(".ocsimap-stops a").first().click();
  await expect(page).toHaveTitle("D’où partez-vous ? · Ocsimap");
});

test("the page says that it waits for the position", async ({ page }) => {
  // As long as the user does not answer the browser
  await page.addInitScript(() => {
    navigator.geolocation.getCurrentPosition = () => {};
  });
  await open(page, toCluny);
  await expect(summary(page)).toHaveText("Recherche de votre position…");
});

test("without a position, the user can choose another start", async ({
  page,
  context,
}) => {
  await context.clearPermissions();
  await open(page, toCluny);
  const message = "Votre position n’est pas disponible.";
  await expect(page.getByText(message)).toBeVisible();
  await choose(mode(page, /À vélo/));
  await choose(mode(page, "Tranquille"));
  await expect(page.getByText(message)).toBeVisible();
  await raisePanel(page);
  await page.getByText("Envoyer le lien").click();
  await expect(page.locator("#os-msg")).toContainText(message);
  await expect(page.locator(".ot-popup")).toHaveCount(0);
  await page.locator(".ocsimap-stops a").first().click();
  await expect(page).toHaveTitle("D’où partez-vous ? · Ocsimap");
});

test("the page says that an end is outside the map", async ({ page }) => {
  await open(page, "/dir?from=48.84%2C2.32&to=45.76%2C4.84");
  await expect(summary(page)).toHaveText(
    "L’un des deux points est hors de la carte.",
  );
});

test("home and work need their user", async ({ page }) => {
  await open(page, "/dir?from=home&to=work");
  await expect(page).toHaveTitle("Où allez-vous ? · Ocsimap");
  await signIn(page, "louise");
  await expect(page.getByText("Se déconnecter").first()).toBeVisible();
  await open(page, "/dir?from=home&to=work");
  await expect(ends(page)).toHaveText(["Domicile", "Travail"]);
  await expectRoutes(page);
  // The middle of the map would tell where the home is
  await page.waitForTimeout(1000);
  expect(await cameraInAddress(page)).toBeNull();
});

test("a link does not show a home without asking", async ({
  page,
  context,
}) => {
  await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await signIn(page, "louise");
  await expect(page.getByText("Se déconnecter").first()).toBeVisible();
  await open(page, "/dir?from=home&to=w56640163&mode=driving");
  const clipboard = () => page.evaluate(() => navigator.clipboard.readText());
  await page.evaluate(() => navigator.clipboard.writeText("nothing"));
  await raisePanel(page);
  const share = page.locator(".ocsimap-panel").getByText("Envoyer le lien");
  await share.click();
  const popup = page.locator(".ot-popup");
  await expect(popup).toContainText("Domicile");
  await popup.getByText("Annuler").click();
  await expect(popup).toBeHidden();
  expect(await clipboard()).toBe("nothing");
  await share.click();
  await popup.getByText("Envoyer le lien").click();
  const message = page.getByText("Lien copié");
  await expect(message).toBeVisible();
  await expect(message).not.toHaveClass(/os-err/);
  const link = new URL(await clipboard());
  expect(Object.fromEntries(link.searchParams)).toEqual({
    from: "48.85021,2.34498",
    to: "w56640163",
    mode: "driving",
  });
  await page.goto(link.href);
  await expectRoutes(page);
});

const film = (page) => page.locator(".ocsimap-ride");
const filmButton = (page, name) =>
  film(page).getByRole("button", { name, exact: true });
const left = (page) => film(page).locator(".ocsimap-cap");
const traveller = (page) => page.locator(".ocsimap-traveller");

const flyAlong = (page) =>
  page.getByRole("button", { name: "Parcourir le trajet" }).click();

// The film of a route in the city
async function startFilm(page) {
  await open(page, toCluny);
  await flyAlong(page);
  await expect(filmButton(page, "Mettre en pause")).toBeVisible();
}

// The map says it to the markers
const isTilted = (marker) =>
  marker.evaluate(
    (element) =>
      getComputedStyle(element).getPropertyValue("--map-pitch") !== "0.0deg",
  );

test("the film of a route follows it to its end", async ({ page }) => {
  await startFilm(page);
  await expect(page.locator(".ocsimap-panel")).toBeHidden();
  await expect(left(page)).toHaveText(/^Encore 1,\d\skm, \d+\smin$/);
  await expect(traveller(page)).toBeInViewport();
  await expect.poll(() => isTilted(traveller(page))).toBe(true);
  // Only the milestones that remain
  const milestones = page.locator(".ocsimap-marker:has(.ocsimap-colour-route)");
  const before = await milestones.count();
  await film(page).getByRole("slider").fill("990");
  await expect.poll(() => milestones.count()).toBeLessThan(before);
  await expect(left(page)).toHaveText("Vous êtes arrivé");
  await filmButton(page, "Recommencer").click();
  await expect(left(page)).toHaveText(/^Encore 1,\d\skm/);
});

test("the film stops and goes on", async ({ page }) => {
  await startFilm(page);
  const slider = film(page).getByRole("slider");
  await expect.poll(() => slider.inputValue().then(Number)).toBeGreaterThan(5);
  const { width, height } = page.viewportSize();
  // The user looks around
  await page.mouse.move(width / 2, height / 3);
  await page.mouse.wheel(0, 100);
  await expect(filmButton(page, "Reprendre")).toBeVisible();
  const stopped = Number(await slider.inputValue());
  await page.waitForTimeout(500);
  expect(Number(await slider.inputValue())).toBe(stopped);
  await page.mouse.click(width / 2, height / 3);
  await expect(filmButton(page, "Mettre en pause")).toBeVisible();
  await expect
    .poll(() => slider.inputValue().then(Number))
    .toBeGreaterThan(stopped);
  // A click that slips a little is still one
  await page.mouse.down();
  await page.mouse.move(width / 2 + 2, height / 3 + 1);
  await page.mouse.up();
  await page.waitForTimeout(500);
  await expect(filmButton(page, "Reprendre")).toBeVisible();
  await traveller(page).click();
  await expect(filmButton(page, "Mettre en pause")).toBeVisible();
});

test("the keys move along the film", async ({ page }) => {
  await startFilm(page);
  await page.keyboard.press("Space");
  await expect(filmButton(page, "Reprendre")).toBeVisible();
  const slider = film(page).getByRole("slider");
  await expect(slider).toHaveAttribute("aria-valuetext", /^Encore 1,\d\skm/);
  await slider.fill("300");
  for (let i = 0; i < 20; i++) await slider.press("ArrowRight");
  await expect(slider).toHaveValue("320");
});

test("the view from above comes back", async ({ page }) => {
  const isAbove = async () => {
    await expect(film(page)).toHaveCount(0);
    await expect(traveller(page)).toHaveCount(0);
    await expectWholeWay(page);
  };
  await startFilm(page);
  await filmButton(page, "Vue du haut").click();
  await isAbove();
  const button = page.getByRole("button", { name: "Parcourir le trajet" });
  await button.press("Enter");
  await expect(traveller(page)).toBeInViewport();
  await page.keyboard.press("Escape");
  await isAbove();
  await expect(button).toBeFocused();
});

test("the user may look elsewhere before the end of the flight back", async ({
  page,
}) => {
  await open(page, "/dir?from=48.8606%2C2.3376&to=w56640163");
  await flyAlong(page);
  await expect.poll(() => isTilted(traveller(page))).toBe(true);
  await page.context().setGeolocation({ latitude: 48.8049, longitude: 2.1204 });
  await filmButton(page, "Vue du haut").click();
  await page.getByRole("button", { name: "Ma position" }).click();
  const device = page.locator(".ocsimap-marker-device");
  await expect(device).toBeInViewport();
  await page.waitForTimeout(1000); // The flight would go back to the route
  await expect(device).toBeInViewport();
});

test("leaving the page ends the film", async ({ page }) => {
  await openMap(page, "/place/w56640163");
  await page.getByRole("link", { name: "Y aller" }).click();
  await flyAlong(page);
  await expect.poll(() => isTilted(traveller(page))).toBe(true);
  await page.goBack();
  const place = page.locator(".ocsimap-marker-selected");
  await expect(place).toBeInViewport();
  await expect(film(page)).toHaveCount(0);
  await expect(traveller(page)).toHaveCount(0);
  await expect.poll(() => isTilted(place)).toBe(false);
  // Nor does it start again alone
  await page.goForward();
  await expectWholeWay(page);
  await expect(film(page)).toHaveCount(0);
});

test("without animations, the film waits for the user", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await open(page, toCluny);
  await flyAlong(page);
  await expect(filmButton(page, "Reprendre")).toBeVisible();
  await expect(traveller(page)).toBeInViewport();
  await expect.poll(() => isTilted(traveller(page))).toBe(true);
  await film(page).getByRole("slider").fill("500");
  await expect(left(page)).toHaveText(/^Encore \d+\sm,/);
});
