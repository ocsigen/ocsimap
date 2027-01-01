// Helpers of the browser tests
"use strict";
const { expect } = require("@playwright/test");

// Signs in as one of the accounts of accounts.sql. The button does nothing
// until the client program has started.
async function signIn(page, name) {
  await page.goto("/settings");
  const form = page.locator(".ot-popup form").first();
  await expect(async () => {
    await page.locator(".os-sign-in-btn").click();
    await expect(form).toBeVisible({ timeout: 500 });
  }).toPass();
  await form.locator("[name=username]").fill(`${name}@ocsimap.test`);
  await form.locator("[name=password]").fill("ocsimap");
  await form.locator("[type=submit]").click();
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

// Touches the middle of what the page does not cover
async function touchMap(page) {
  const { width, height } = page.viewportSize();
  const panel = await page.locator(".ocsimap-panel").boundingBox();
  const right = panel.x + panel.width;
  if (right < width) await page.mouse.click((right + width) / 2, height / 2);
  else await page.mouse.click(width / 2, panel.y / 2);
}

// Follows a link of the page, even in a closed menu, and waits for its page
async function follow(page, path) {
  await page.evaluate((path) => {
    [...document.links].find((link) => link.pathname === path).click();
  }, path);
  await page.waitForURL((url) => url.pathname === path);
}

module.exports = { signIn, cameraInAddress, open, openMap, touchMap, follow };
