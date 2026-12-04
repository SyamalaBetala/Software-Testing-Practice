
# UI Automation Testing with Playwright

## Project Overview

This project contains automated UI tests created using Python, Playwright, and pytest.

The tests are performed on [SauceDemo](https://www.saucedemo.com/), a sample e-commerce website, to verify login functionality and basic shopping cart operations.


## Test Scenarios

The following UI test scenarios are automated:

| Test Case | Description |
|---|---|
| TC01 | Verify login with valid credentials |
| TC02 | Verify login with invalid credentials |
| TC03 | Verify login with empty fields |
| TC04 | Verify that products are displayed |
| TC05 | Verify that a product can be added to the cart |
| TC06 | Verify that a product can be removed from the cart |



## Tools and Technologies

- Python
- Playwright (Sync API)
- pytest
- Chromium
- Visual Studio Code

## Test Execution

Run the following command from the `UI_Automation` folder:

```bash
python -m pytest test_ui.py -v
```

## Test Results

All 6 automated UI test cases passed successfully.



## Setup Instructions

1. Clone this repository.
2. Navigate to the `UI_Automation` folder.
3. Install the required Python packages:

```bash
pip install pytest playwright
```

4. Install the Chromium browser:

```bash
python -m playwright install chromium
```

5. Run the test suite:

```bash
python -m pytest test_ui.py -v
```

## Note

This project was developed for learning and practicing UI automation testing. SauceDemo is used as a sample application for test execution.