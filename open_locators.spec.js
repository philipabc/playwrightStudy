import { test, expect } from "@playwright/test";

test("打开 Locators 文档", async ({ page }) => {
  await page.goto("https://playwright.dev");
  await page.getByRole("button", { name: /Search/ }).click();
  await page.getByRole("searchbox", { name: "Search" }).fill("locators");

  await page.getByRole("listbox", { name: "Search" })
    .getByRole("option").first()
    .getByRole("link").click();

  await expect(page).toHaveURL(/\/docs\/locators/);
  await expect(page).toHaveTitle("Locators | Playwright");
});