const path = require("node:path");
const { chromium } = require("playwright");

const screenshotPath = path.join(__dirname, "open_locators.png");

async function main() {
  const browser = await chromium.launch({ headless: true });

  try {
    const page = await browser.newPage();
    await page.goto("https://playwright.dev", { waitUntil: "load" });

    await page.getByRole("button", { name: /Search/ }).click();
    await page.getByRole("searchbox", { name: "Search" }).fill("locators");

    const firstResult = page
      .getByRole("listbox", { name: "Search" })
      .getByRole("option")
      .first();
    await firstResult.waitFor({ state: "visible" });
    await firstResult.getByRole("link").click();

    await page.waitForURL("**/docs/locators");
    await page.getByRole("heading", { name: "Locators", exact: true }).waitFor();

    const title = await page.title();
    if (title !== "Locators | Playwright") {
      throw new Error(`Unexpected page title: ${title}`);
    }

    await page.screenshot({ path: screenshotPath });
    console.log(`Page title: ${title}`);
    console.log(`Screenshot: ${screenshotPath}`);
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
