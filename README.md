# Playwright study

## JavaScript test

```powershell
npm ci
npx playwright install chromium
npx playwright test open_locators.spec.js
```

Add `--headed` to show the browser while the test runs.

## Python script

Install the Python dependency and Chromium:

```powershell
python -m pip install -r requirements.txt
python -m playwright install chromium
python open_locators.py
```

The script prints the page title and saves `open_locators.png` beside itself.

Run the asynchronous version with:

```powershell
python open_locators_async.py
```

It prints the page title and saves `open_locators_async.png`.
