// Places: found by a search, in a category or on the map.
"use strict";
const { test, expect } = require("@playwright/test");
const { open, openMap, touchMap, follow } = require("./helpers");

const cluny = "/place/w56640163";
const searchField = (page) => page.getByRole("combobox");

// Whether a request calls this function of the server
const calls = (name) => (request) =>
  (request.postData() || "").includes(`.${name}`);

test("a search leads to a place, then remembers it", async ({ page }) => {
  await openMap(page, "/");
  await page.keyboard.press("/");
  await expect(searchField(page)).toBeFocused();
  await searchField(page).pressSequentially("musee de clun");
  await page.getByRole("option", { name: "Musée de Cluny" }).first().click();
  await expect(page).toHaveTitle("Musée de Cluny · Ocsimap");
  expect(new URL(page.url()).pathname).toBe(cluny);
  await expect(page.locator(".ocsimap-marker-label")).toHaveText(
    "Musée de Cluny",
  );
  await page.goto("/search");
  await expect(
    page.getByRole("link", { name: "Musée de Cluny" }),
  ).toBeVisible();
});

test("the results of a search have an address", async ({ page }) => {
  await openMap(page, "/search");
  await searchField(page).fill("cluny");
  await searchField(page).press("Enter");
  await page.waitForURL(/\/search\?q=cluny/);
  const result = page.getByRole("link", { name: "Musée de Cluny" }).first();
  await expect(result).toBeVisible();
  await page.reload();
  await expect(result).toBeVisible();
});

test("leaving the field is not a search", async ({ page }) => {
  await openMap(page, "/search");
  await searchField(page).fill("cluny");
  await page.locator(".ocsimap-brand h1").click();
  await expect(searchField(page)).not.toBeFocused();
  expect(new URL(page.url()).searchParams.get("q")).toBeNull();
});

test("the places of a category follow the map", async ({ page }) => {
  await openMap(page, "/category/museum");
  const rows = page.locator(".ocsimap-list .ocsimap-row");
  const markers = page.locator(".ocsimap-marker");
  await expect(rows.first()).toBeVisible();
  await expect(async () =>
    expect(await markers.count()).toBe(await rows.count()),
  ).toPass();
  await rows.first().hover();
  await expect(page.locator(".ocsimap-marker.ocsimap-pointed")).toHaveCount(1);
  // A forest, near Fontainebleau
  await openMap(
    page,
    "/category/museum?__nl_n_ocsimap-at.at=48.38%2C2.62%2C15",
  );
  await expect(rows).toHaveCount(0);
  await expect(markers).toHaveCount(0);
});

test("a page does not wait for its places", async ({ page }) => {
  const late = [];
  await page.route("**/*", (route) =>
    calls("find_places")(route.request()) ? late.push(route) : route.fallback(),
  );
  await openMap(page, "/");
  await follow(page, "/category/museum");
  await expect(page).toHaveTitle("Musées · Ocsimap");
  await expect(page.locator(".ot-icon-spinner")).toBeVisible();
  for (const route of late) await route.continue();
  await expect(
    page.locator(".ocsimap-list .ocsimap-row").first(),
  ).toBeVisible();
  await expect(page.locator(".ot-icon-spinner")).toHaveCount(0);
});

test("a page says that its places are missing", async ({ page }) => {
  await page.route("**/*", (route) =>
    calls("find_places")(route.request()) ? route.abort() : route.fallback(),
  );
  await openMap(page, "/");
  await follow(page, "/category/museum");
  const panel = page.locator(".ocsimap-panel");
  await expect(panel.getByText("L’opération a échoué")).toBeVisible();
});

test("the places stay when the next ones are missing", async ({ page }) => {
  await openMap(page, "/category/museum");
  const rows = page.locator(".ocsimap-list .ocsimap-row");
  await expect(rows.first()).toBeVisible();
  const before = await rows.allTextContents();
  await page.route("**/*", (route) =>
    calls("find_places")(route.request()) ? route.abort() : route.fallback(),
  );
  // From the top of the window, where there is no marker
  const { width } = page.viewportSize();
  await page.mouse.move(width - 20, 20);
  await page.mouse.down();
  await page.mouse.move(width - 120, 80, { steps: 5 });
  await page.mouse.up();
  await expect(page.getByText("L’opération a échoué")).toBeVisible();
  expect(await rows.allTextContents()).toEqual(before);
});

test("a search says when it fails", async ({ page }) => {
  await openMap(page, "/search");
  const failure = page.getByRole("alert");
  await expect(failure).toBeHidden();
  await page.route("**/*", (route) =>
    calls("suggest")(route.request()) ? route.abort() : route.fallback(),
  );
  await searchField(page).fill("cluny");
  await expect(failure).toHaveText(/L’opération a échoué/);
  await page.unrouteAll();
  await searchField(page).fill("musée de cluny");
  await expect(page.getByRole("option").first()).toBeVisible();
  await expect(failure).toBeHidden();
});

test("a search with a number and a town", async ({ page }) => {
  await openMap(page, "/search");
  await searchField(page).fill("24, rue du Sommerard, 75005 Paris");
  await expect(
    page.getByRole("option", { name: "24 rue du Sommerard" }).first(),
  ).toBeVisible();
});

for (const query of ["%3F%3F", "%00", "%FF", "a".repeat(300)])
  test(`a search for ${query.slice(0, 9)} finds nothing`, async ({ page }) => {
    await page.goto(`/search?q=${query}`);
    await expect(page.locator(".ocsimap-brand")).toBeVisible();
    await expect(page.locator(".ocsimap-list .ocsimap-row")).toHaveCount(0);
  });

for (const url of ["/place/n1", "/place/museum", "/category/castle", "/none"])
  test(`${url} does not exist`, async ({ page }) => {
    const response = await page.goto(url);
    expect(response.status()).toBe(404);
    await expect(page.getByText("Cette page n’existe pas")).toBeVisible();
  });

test("an address with a wrong position shows the map", async ({ page }) => {
  await openMap(page, "/?__nl_n_ocsimap-at.at=nowhere");
});

test("the handle raises and lowers the panel", async ({ page }) => {
  await openMap(page, "/category/museum");
  const handle = page.getByRole("button", { name: /panneau/ });
  test.skip(!(await handle.isVisible()), "The panel is beside the map");
  const top = async () => (await handle.boundingBox()).y;
  const middle = page.viewportSize().height / 2;
  await expect.poll(top).toBe(middle);
  await handle.click();
  await expect.poll(top).toBeLessThan(middle / 2);
  // The map still shows something, so the list still has places
  await expect(
    page.locator(".ocsimap-list .ocsimap-row").first(),
  ).toBeVisible();
  await handle.click();
  await expect.poll(top).toBe(middle);
});

// Where a restaurant is in the middle of the map, then a name without a page,
// that of a courtyard
const at = "/?__nl_n_ocsimap-at.at=";
const restaurant = `${at}48.85265%2C2.34540%2C18.0`;
const courtyard = `${at}48.85665%2C2.31273%2C18.0`;
const courtyardName = "Cour d'Honneur";

// The map draws its names after its ground
async function touchUntil(page, done) {
  await expect(async () => {
    await touchMap(page);
    await done();
  }).toPass();
}

test("the map opens places and points", async ({ page }) => {
  await openMap(page, restaurant);
  await touchUntil(page, () => page.waitForURL(/\/place\//, { timeout: 1000 }));
  await expect(page.getByRole("link", { name: "Y aller" })).toBeVisible();
  await page.mouse.click(page.viewportSize().width - 60, 200, {
    button: "right",
  });
  await expect(page).toHaveTitle("Repère · Ocsimap");
});

test("a name of the map without a page is a point", async ({ page }) => {
  await openMap(page, courtyard);
  await touchUntil(page, () => page.waitForURL(/\/point\//, { timeout: 1000 }));
  // Only this program knows the name: a link does not have it.
  await expect(page).toHaveTitle(`${courtyardName} · Ocsimap`);
  const link = page.url();
  await page.getByRole("link", { name: "Y aller" }).click();
  await expect(page.locator(".ocsimap-panel")).toContainText(courtyardName);
  await open(page, link);
  await expect(page).toHaveTitle("Repère · Ocsimap");
});

test("a late answer does not change the page", async ({ page }) => {
  const late = [];
  await page.route("**/*", (route) =>
    calls("exists")(route.request()) ? late.push(route) : route.fallback(),
  );
  await openMap(page, restaurant);
  await touchUntil(page, () =>
    expect.poll(() => late.length, { timeout: 1000 }).toBeGreaterThan(0),
  );
  await follow(page, "/category/museum");
  for (const route of late) await route.continue();
  await page.waitForTimeout(1000);
  await expect(page).toHaveTitle("Musées · Ocsimap");
});

test("a touch says when it fails", async ({ page }) => {
  await page.route("**/*", (route) =>
    calls("exists")(route.request()) ? route.abort() : route.fallback(),
  );
  await openMap(page, restaurant);
  const message = page.getByText("L’opération a échoué");
  await touchUntil(page, () => expect(message).toBeVisible({ timeout: 1000 }));
});
