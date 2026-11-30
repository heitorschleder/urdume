import { existsSync } from "node:fs";
import { fileURLToPath } from "node:url";

import { defineConfig } from "@playwright/test";

/**
 * Screenshots of the specimen's web build at phone and desktop widths, for review.
 * Build first: cd example && fvm flutter build web
 * APP_PORT  port the build is served on (default 5556)
 */
const appPort = Number(process.env.APP_PORT ?? 5556);
const webBuild = fileURLToPath(new URL("../example/build/web", import.meta.url));
if (!existsSync(`${webBuild}/main.dart.js`)) {
  throw new Error(`No web build at ${webBuild}. Run: cd example && fvm flutter build web`);
}

export default defineConfig({
  testDir: ".",
  retries: 0,
  reporter: [["list"]],
  timeout: 60_000,
  expect: { timeout: 15_000 },
  use: {
    baseURL: `http://127.0.0.1:${appPort}`,
    browserName: "chromium",
  },
  projects: [
    { name: "phone", use: { viewport: { width: 390, height: 844 } } },
    { name: "desktop", use: { viewport: { width: 1440, height: 900 } } },
  ],
  webServer: {
    command: `python3 -m http.server ${appPort} --bind 127.0.0.1 --directory "${webBuild}"`,
    url: `http://127.0.0.1:${appPort}`,
    reuseExistingServer: !process.env.CI,
  },
});
