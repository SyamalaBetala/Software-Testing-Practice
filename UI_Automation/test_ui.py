from playwright.sync_api import sync_playwright, expect

def test_valid_login():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        page = browser.new_page()

        page.goto("https://www.saucedemo.com/")

        page.locator("#user-name").fill("standard_user")
        page.locator("#password").fill("secret_sauce")
        page.locator("#login-button").click()

        assert page.url.endswith("inventory.html")
        assert page.locator(".title").inner_text() == "Products"

        browser.close()



def test_invalid_login():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        page = browser.new_page()

        page.goto("https://www.saucedemo.com/")

        page.locator("#user-name").fill("invalid_user")
        page.locator("#password").fill("wrong_password")
        page.locator("#login-button").click()

        error_message = page.locator("[data-test='error']").inner_text()

        assert "Username and password do not match" in error_message

        browser.close()


def test_empty_login():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        page = browser.new_page()

        page.goto("https://www.saucedemo.com/")

        page.locator("#login-button").click()

        error_message = page.locator("[data-test='error']").inner_text()

        assert "Username is required" in error_message

        browser.close()


def test_products_display():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        page = browser.new_page()

        page.goto("https://www.saucedemo.com/")

        page.locator("#user-name").fill("standard_user")
        page.locator("#password").fill("secret_sauce")
        page.locator("#login-button").click()

        expect(page.locator(".inventory_item")).to_have_count(6)

        first_product = page.locator(".inventory_item_name").first

        expect(first_product).to_have_text("Sauce Labs Backpack")


def test_add_product_to_cart():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        page = browser.new_page()

        page.goto("https://www.saucedemo.com/")

        # Login
        page.locator("#user-name").fill("standard_user")
        page.locator("#password").fill("secret_sauce")
        page.locator("#login-button").click()

        # Add product to cart
        page.locator("[data-test='add-to-cart-sauce-labs-backpack']").click()

        # Verify cart badge
        assert page.locator(".shopping_cart_badge").inner_text() == "1"

        # Open cart
        page.locator(".shopping_cart_link").click()

        # Verify product in cart
        assert page.locator(".cart_item .inventory_item_name").inner_text() == "Sauce Labs Backpack"

        browser.close()


def test_remove_product_from_cart():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        page = browser.new_page()

        page.goto("https://www.saucedemo.com/")

        # Login
        page.locator("#user-name").fill("standard_user")
        page.locator("#password").fill("secret_sauce")
        page.locator("#login-button").click()

        # Add product to cart
        page.locator("[data-test='add-to-cart-sauce-labs-backpack']").click()

        # Open cart
        page.locator(".shopping_cart_link").click()

        # Remove product
        page.locator("[data-test='remove-sauce-labs-backpack']").click()

        # Verify cart is empty
        expect(page.locator(".cart_item")).to_have_count(0)
        expect(page.locator(".shopping_cart_badge")).to_have_count(0)

        browser.close()