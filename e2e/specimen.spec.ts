import { mkdirSync } from "node:fs";

import { expect, type Page, test } from "@playwright/test";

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

async function walk(page: Page, palette: string) {
  const height = page.viewportSize()?.height ?? 800;
  await shot(page, `${palette}-1`);
  for (let part = 2; part <= 4; part++) {
    await page.mouse.move(100, 300);
    await page.mouse.wheel(0, height - 120);
    await shot(page, `${palette}-${part}`);
  }
  await page.mouse.wheel(0, -10_000);
}

test("specimen in both palettes", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByRole("button", { name: "Send Pix" })).toBeVisible();
  await walk(page, "vintem");

  await page.getByRole("radio", { name: "Balaio" }).click();
  await expect(page.getByRole("radio", { name: "Balaio" })).toBeChecked();
  await walk(page, "balaio");
});

test("amount error, snack bar and dialog", async ({ page }) => {
  await page.goto("/");
  const amount = page.getByRole("textbox", { name: "Amount (R$)" });
  await expect(async () => {
    await amount.click();
    await amount.pressSequentially("250000", { delay: 10 });
    await expect(amount).toHaveValue("2.500,00", { timeout: 1_000 });
  }).toPass({ timeout: 20_000 });
  await page.getByRole("button", { name: "Send Pix" }).click();
  await shot(page, "states-error-snackbar");

  await page.getByRole("button", { name: "Open dialog" }).click();
  await expect(page.getByText("Leave without confirming?")).toBeVisible();
  await shot(page, "states-dialog");
});
