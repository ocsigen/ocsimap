// The reviews of a place. Those of this museum are in accounts.sql.
"use strict";
const { test, expect } = require("@playwright/test");
const { open, raisePanel } = require("./helpers");

const museum = "/place/w56640163";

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
  await open(page, "/place/w4208595");
  await expect(page.getByText("Pas encore d’avis.")).toBeVisible();
});
