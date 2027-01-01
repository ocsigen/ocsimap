// Helpers of the browser tests
"use strict";
const { expect } = require("@playwright/test");

// Uses a button until its popup is there: it does nothing until the client
// program has started. A key works even where the panel of a phone hides it.
async function openPopup(page, button) {
  const popup = page.locator(".ot-popup");
  await expect(async () => {
    if (!(await popup.isVisible())) await button.press("Enter");
    await expect(popup).toBeVisible({ timeout: 1000 });
  }).toPass();
  return popup;
}

// Signs in as one of the accounts of accounts.sql, in a page that asks for it.
// The button does nothing until the client program has started.
async function signInHere(page, name) {
  const form = page.locator(".ot-popup form").first();
  await expect(async () => {
    await page.locator(".os-sign-in-btn").click();
    await expect(form).toBeVisible({ timeout: 500 });
  }).toPass();
  await form.locator("[name=username]").fill(`${name}@ocsimap.test`);
  await form.locator("[name=password]").fill("ocsimap");
  await form.locator("[type=submit]").click();
}

async function signIn(page, name) {
  await page.goto("/settings");
  await signInHere(page, name);
}

// The camera in the address of the page: "latitude,longitude,zoom", or null
async function cameraInAddress(page) {
  const { searchParams } = new URL(page.url());
  return searchParams.get("__nl_n_ocsimap-at.at");
}

// Opens [path] in [page] and waits for the map
async function open(page, path) {
  await page.goto(path);
  await expect(page.locator(".ocsimap-map > div").first()).toBeAttached();
}

// The same, for a public page: the map writes its position in the address
async function openMap(page, path) {
  await open(page, path);
  await expect.poll(() => cameraInAddress(page)).not.toBeNull();
}

// Touches the middle of what the page does not cover, or [below] it
async function touchMap(page, { below = 0 } = {}) {
  const { width, height } = page.viewportSize();
  const sheet = page.locator(".ocsimap-panel");
  // Waits for the panel to stop moving
  await sheet.hover({ trial: true, position: { x: 100, y: 10 } });
  const panel = await sheet.boundingBox();
  const right = panel.x + panel.width;
  if (right < width)
    await page.mouse.click((right + width) / 2, height / 2 + below);
  else await page.mouse.click(width / 2, panel.y / 2 + below);
}

// On a phone, the whole panel
async function raisePanel(page) {
  const handle = page.getByRole("button", { name: /panneau/ });
  if (await handle.isVisible()) await handle.click();
}

// Follows a link of the page, even in a closed menu, and waits for its page
async function follow(page, path) {
  await page.evaluate((path) => {
    [...document.links].find((link) => link.pathname === path).click();
  }, path);
  await page.waitForURL((url) => url.pathname === path);
}

module.exports = {
  signIn,
  signInHere,
  openPopup,
  cameraInAddress,
  open,
  openMap,
  touchMap,
  raisePanel,
  follow,
};
