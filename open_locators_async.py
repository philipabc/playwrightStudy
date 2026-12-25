import asyncio
import re
from pathlib import Path

from playwright.async_api import async_playwright


OUTPUT_PATH = Path(__file__).resolve().parent / "open_locators_async.png"


async def main():
    async with async_playwright() as playwright:
        browser = await playwright.chromium.launch(headless=True)
        try:
            page = await browser.new_page()
            await page.goto("https://playwright.dev", wait_until="load")

            await page.get_by_role("button", name=re.compile("Search")).click()
            await page.get_by_role("searchbox", name="Search").fill("locators")

            first_result = (
                page.get_by_role("listbox", name="Search")
                .get_by_role("option")
                .first
            )
            await first_result.wait_for(state="visible")
            await first_result.get_by_role("link").click()

            await page.wait_for_url("**/docs/locators")
            await page.get_by_role(
                "heading", name="Locators", exact=True
            ).wait_for(state="visible")

            title = await page.title()
            if title != "Locators | Playwright":
                raise RuntimeError(f"Unexpected page title: {title}")

            await page.screenshot(path=str(OUTPUT_PATH))
            print(f"Page title: {title}")
            print(f"Screenshot: {OUTPUT_PATH}")
        finally:
            await browser.close()


if __name__ == "__main__":
    asyncio.run(main())
