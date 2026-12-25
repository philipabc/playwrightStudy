import re
from pathlib import Path

from playwright.sync_api import sync_playwright


OUTPUT_PATH = Path(__file__).resolve().parent / "open_locators.png"


def main():
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(headless=True)
        try:
            page = browser.new_page()
            page.goto("https://playwright.dev", wait_until="load")

            page.get_by_role("button", name=re.compile("Search")).click()
            page.get_by_role("searchbox", name="Search").fill("locators")

            first_result = (
                page.get_by_role("listbox", name="Search")
                .get_by_role("option")
                .first
            )
            first_result.wait_for(state="visible")
            first_result.get_by_role("link").click()

            page.wait_for_url("**/docs/locators")
            page.get_by_role("heading", name="Locators", exact=True).wait_for(
                state="visible"
            )
            title = page.title()
            if title != "Locators | Playwright":
                raise RuntimeError(f"Unexpected page title: {title}")

            page.screenshot(path=str(OUTPUT_PATH))
            print(f"Page title: {title}")
            print(f"Screenshot: {OUTPUT_PATH}")
        finally:
            browser.close()


if __name__ == "__main__":
    main()
