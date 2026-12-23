# VIP extensibility

[VIP](https://posit-dev.github.io/vip/) (Verified Installation of Posit) checks that Posit Team is installed correctly and working. You can also add your own tests to it. This folder has a small example: a Shiny app, and a test that uses the app the way a person would.

Want to see it first? Watch the [demo video](vip-extensibility-demo.mp4) (under 3 minutes, music only, no narration). If it doesn't play in your browser, download it.

## Try VIP first (no server or login needed)

This runs VIP's built-in checks against Posit's public Package Manager. It takes about a minute.

```bash
uv tool install posit-vip
vip install        # sets up the browser VIP uses
vip verify --package-manager-url https://p3m.dev
```

A few tests are skipped, because they need a token or settings that this command doesn't give. That's expected.

## Test your own app on Connect

What's here:

- `app/`: a dummy sales app, with made-up data. Pick a region, see the total, and download the report.
- `broken/`: the same data with one column renamed, which breaks the app.
- `tests/test_app.feature`: what to check, in plain English.
- `tests/test_app.py`: how to check it.

1. Install VIP with the `shiny` package, which the test uses:

   ```bash
   uv tool install --upgrade posit-vip --with shiny
   vip install
   ```

2. Deploy the app to a **staging** Connect server that you have added with `rsconnect add`:

   ```bash
   rsconnect deploy shiny -n <your-server> --title "Dummy sales app" app/
   ```

3. Tell the test where the app is. Use the direct content URL, not the dashboard page:

   ```bash
   export VIP_APP_URL="https://connect.example.com/content/<guid>/"
   ```

4. Run only the app test. A window opens for you to sign in, then the test runs with no window:

   ```bash
   vip verify --connect-url https://connect.example.com --interactive-auth \
     --extensions ./tests --filter test_sales_dashboard
   ```

5. If your server uses single sign-on, copy `vip.example.toml` to `vip.toml`, edit it, and use `--config vip.toml` instead of `--connect-url`. Otherwise two of VIP's sign-in checks fail.

6. To run it together with VIP's own Connect checks, leave off `--filter`. This takes longer, and VIP publishes temporary content to the server and removes it afterwards.

To see it fail, copy `broken/sales.csv` over `app/sales.csv`, deploy again, and rerun step 4. The page still loads, but the total is an error.

For real use, swap in an app your team depends on, and change the two test files to match what people do in it.

To present this yourself, see [LIVE-DEMO.md](LIVE-DEMO.md).

More: [Extending VIP](https://posit-dev.github.io/vip/guide/#extending-vip) · [PLAN.md](PLAN.md)
