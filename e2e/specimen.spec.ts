import { mkdirSync } from "node:fs";

import { expect, type Locator, type Page, test } from "@playwright/test";

/**
 * Walks the specimen in both palettes and saves screenshots/<palette>-<part>-<width>.png.
 * Flutter draws on a canvas, so the page does not scroll as a document; scroll with the mouse
 * wheel and capture the viewport at each stop.
 */
const screenshots = new URL("./screenshots/", import.meta.url);
mkdirSync(screenshots, { recursive: true });

async function shot(page: Page, name: string) {
  await page.waitForTimeout(600);
  const width = page.viewportSize()?.width;
  await page.screenshot({ path: new URL(`${name}-${width}.png`, screenshots).pathname });
}

/** Captures the page part by part until the footer line is on screen (at most 9 parts). */
async function walk(page: Page, palette: string) {
  const height = page.viewportSize()?.height ?? 800;
  const footer = page.getByText("Names, keys and amounts on this page are sample data.");
  await shot(page, `${palette}-1`);
  for (let part = 2; part <= 9 && !(await onScreen(page, footer)); part++) {
    await page.mouse.move(100, 300);
    await page.mouse.wheel(0, height - 120);
    await shot(page, `${palette}-${part}`);
  }
}

/** Whether [target] is laid out inside the viewport (Flutter keeps near-screen widgets in the tree too). */
async function onScreen(page: Page, target: Locator) {
  if ((await target.count()) === 0) return false;
  const box = await target.first().boundingBox();
  const height = page.viewportSize()?.height ?? 800;
  return box !== null && box.y >= 0 && box.y + box.height <= height;
}

/** Flutter only puts widgets near the screen in the accessibility tree: wheel until [target] is on screen. */
async function scrollTo(page: Page, target: Locator) {
  await page.mouse.move(100, 300);
  for (let i = 0; i < 40 && !(await onScreen(page, target)); i++) {
    await page.mouse.wheel(0, 300);
    await page.waitForTimeout(150);
  }
  await expect(target).toBeVisible();
}

test("specimen in both palettes", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByRole("button", { name: "Send Pix" }).first()).toBeVisible();
  await expect(page.getByRole("button", { name: "Statement" })).toBeVisible();
  await walk(page, "vintem");
  await page.goto("/");

  // Flutter 3.50 exposes segments as buttons; the palette switch itself is covered by the
  // specimen's widget tests, and the screenshots show it.
  await page.getByRole("button", { name: "Balaio" }).click();
  await walk(page, "balaio");
});

test("amount error, snack bar and dialog", async ({ page }) => {
  await page.goto("/");
  const amount = page.getByRole("textbox", { name: "Amount (R$)" });
  await scrollTo(page, amount);
  await expect(async () => {
    await amount.click();
    await amount.pressSequentially("250000", { delay: 10 });
    await expect(amount).toHaveValue("2.500,00", { timeout: 1_000 });
  }).toPass({ timeout: 20_000 });
  await page.getByRole("button", { name: "Copy code" }).click();
  await shot(page, "states-error-snackbar");

  const open = page.getByRole("button", { name: "Open dialog" });
  await scrollTo(page, open);
  await open.click();
  await expect(page.getByText("Leave without confirming?")).toBeVisible();
  await shot(page, "states-dialog");
});
