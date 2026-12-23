"""Use the sales dashboard the way a person would, in a headless browser."""

import csv
import os

import pytest
from pytest_bdd import given, parsers, scenario, then, when
from shiny.playwright import controller


@pytest.mark.connect
@scenario("test_app.feature", "The sales team can get their regional report")
def test_sales_dashboard():
    pass


@given("the sales dashboard is deployed", target_fixture="app_url")
def app_url():
    url = os.environ.get("VIP_APP_URL")
    if not url:
        pytest.skip("Set VIP_APP_URL to the app's direct content URL")
    return url


@when("a person opens the dashboard")
def open_dashboard(page, app_url):
    page.goto(app_url)
    # The page can load before Shiny is ready, so wait for Shiny itself.
    page.wait_for_function(
        "() => window.Shiny?.shinyapp?.isConnected()", timeout=60_000
    )


@when(parsers.parse('they pick the "{region}" region'))
def pick_region(page, region):
    controller.InputSelect(page, "region").set(region)


@then(parsers.parse('the total revenue is "{total}"'))
def total_is(page, total):
    controller.OutputText(page, "total").expect_value(total, timeout=15_000)


@then(parsers.parse('they can download a report for "{region}"'))
def download_report(page, region):
    with page.expect_download() as download:
        page.locator("#report").click()
    with open(download.value.path(), newline="") as f:
        rows = list(csv.DictReader(f))
    assert rows, "The report is empty"
    assert {row["region"] for row in rows} == {region}
