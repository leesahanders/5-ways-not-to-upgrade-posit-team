# Plan and notes: VIP extensibility demo

To try it, start with [README.md](README.md). To present it, see [LIVE-DEMO.md](LIVE-DEMO.md).

## What the demo shows

1. **VIP working** on a real Connect server.
2. **How to add your own test,** using an app that stands in for one a team depends on.
3. **What it looks like when that test fails, then passes.** VIP's own checks pass both times. Only the added test notices the broken app.

## How it works

VIP can load your own tests with `--extensions`. It already includes Playwright, which drives a real browser with no window ("headless"), and it shares the signed-in session with your test. So the test can open an app on Connect and use it like a person would: pick a region, check the total, download the report.

This is close to what shinytest2 does for R:

| | shinytest2 | A VIP extension |
|---|---|---|
| Written in | R | Python |
| Usually tests | The app's code, before deploying | The deployed app, after an upgrade |
| Sign-in | You handle it | VIP handles it |
| Results | testthat output | The VIP report, next to the product checks |

The app itself can be R or Python. Shiny's test helpers used here (`shiny.playwright`) are written for Shiny for Python, so for an R app use plain Playwright locators such as `page.locator("#total")`.

## What was tested

On 2026-12-23, with VIP 2026.12.2 and Shiny for Python 1.11.0, against a staging Connect server (2026.06.1) that uses single sign-on:

| Run | Result |
|---|---|
| VIP's own checks only | 27 passed, 0 failed |
| With the dashboard test, dashboard broken | 27 passed, 1 failed (the dashboard test) |
| With the dashboard test, dashboard fixed | 28 passed, 0 failed |
| The short version in `LIVE-DEMO.md`, dashboard fixed | 10 passed, 0 failed, in 16 seconds |

Full runs took about 4 to 5 minutes, without `test_connect_system_checks`. That check ran past VIP's 5-minute limit on this server.

**Not tested:** `--headless-auth`, which signs in with no window. These runs used `--interactive-auth`.

## Ideas for later

- Add a "check the no's" test: open the app with no sign-in, and confirm it doesn't appear.
- Run it on a schedule in CI.
- Point it at a team's real most-used app.

## References

- [Extending VIP](https://posit-dev.github.io/vip/guide/#extending-vip)
- [VIP test architecture](https://github.com/posit-dev/vip/blob/main/docs/test-architecture.md)
- [End-to-end testing in Shiny for Python](https://shiny.posit.co/py/docs/end-to-end-testing.html)
- [shinytest2](https://rstudio.github.io/shinytest2/)
