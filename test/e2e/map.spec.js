// The map: it stays in place from a page to another, and the address of the
// pages follows it.
"use strict";
const { test, expect } = require("@playwright/test");
const { openMap, cameraInAddress, touchMap, follow } = require("./helpers");

// Moves the map with the mouse, where no page covers it
async function moveMap(page) {
  const { width } = page.viewportSize();
  await page.mouse.move(width - 100, 250);
  await page.mouse.down();
  await page.mouse.move(width - 200, 200, { steps: 4 });
  await page.mouse.up();
}

test("the map does not move when the page changes", async ({ page }) => {
  await openMap(page, "/");
  // A mark that a new map, or a new document, would not have
  await page.evaluate(() => {
    document.querySelector(".ocsimap-map").dataset.mark = "same";
  });
  const camera = await cameraInAddress(page);
  // On a phone, the height of the panel changes the latitude in the middle
  const [, ...sameForAll] = camera.split(",");
  for (const path of ["/settings", "/about", "/"]) {
    await follow(page, path);
    await expect(page.locator(".ocsimap-map")).toHaveAttribute(
      "data-mark",
      "same",
    );
    await expect
      .poll(() => cameraInAddress(page))
      .toContain(sameForAll.join(","));
  }
  await expect.poll(() => cameraInAddress(page)).toBe(camera);
});

test("the address does not say where the device is", async ({
  page,
  context,
}) => {
  await context.grantPermissions(["geolocation"]);
  await context.setGeolocation({ latitude: 48.8738, longitude: 2.295 });
  await openMap(page, "/category/museum");
  const camera = await cameraInAddress(page);
  const count = page.locator(".ocsimap-cap p");
  await expect(count).toHaveText(/lieu/);
  const before = await count.textContent();
  await page.getByRole("button", { name: "Ma position" }).click();
  await expect(count).not.toHaveText(before);
  await expect(page.locator(".ocsimap-marker-device")).toBeVisible();
  expect(await cameraInAddress(page)).toBe(camera);
  await follow(page, "/");
  await moveMap(page);
  await page.waitForTimeout(1000); // The map would write where it is
  expect(await cameraInAddress(page)).toBeNull();
});

test("the back button shows the map as it was", async ({ page }) => {
  await openMap(page, "/");
  const camera = await cameraInAddress(page);
  await follow(page, "/settings");
  await moveMap(page);
  await expect.poll(() => cameraInAddress(page)).not.toBe(camera);
  await page.goBack();
  await expect(page).toHaveTitle("Explorer · Ocsimap");
  await expect.poll(() => cameraInAddress(page)).toBe(camera);
});

test("the address follows the map", async ({ page }) => {
  await openMap(page, "/");
  const camera = await cameraInAddress(page);
  await moveMap(page);
  await expect.poll(() => cameraInAddress(page)).not.toBe(camera);
});

test("a link shows the map where it was", async ({ page }) => {
  await openMap(page, "/");
  const before = await cameraInAddress(page);
  await moveMap(page);
  await expect.poll(() => cameraInAddress(page)).not.toBe(before);
  const camera = await cameraInAddress(page);
  await openMap(page, page.url());
  await page.waitForTimeout(500); // The map writes where it is
  expect(await cameraInAddress(page)).toBe(camera);
});

test("the keyboard moves the map", async ({ page }) => {
  await openMap(page, "/");
  await touchMap(page);
  for (const key of ["ArrowLeft", "+"]) {
    const camera = await cameraInAddress(page);
    await page.keyboard.press(key);
    await expect.poll(() => cameraInAddress(page)).not.toBe(camera);
  }
});

test("without its map, the application says so and works", async ({ page }) => {
  await page.route("**/map/idf.map", (route) => route.abort());
  await page.goto("/");
  await expect(page.getByText("La carte ne peut pas être")).toBeVisible();
  await follow(page, "/category/museum");
  await expect(page).toHaveTitle("Musées · Ocsimap");
});

// No place around
const seine = "48.85880%2C2.33600%2C19.0";

test("touching the background does nothing", async ({ page }) => {
  await openMap(page, `/about?__nl_n_ocsimap-at.at=${seine}`);
  const { width } = page.viewportSize();
  await page.mouse.click(width - 100, 200);
  await follow(page, "/");
});
