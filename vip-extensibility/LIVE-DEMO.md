# Run this demo live

How to set this up on a new Connect server and run it yourself during a webinar. If anything goes wrong on the day, open the saved reports in [`reports/`](reports/).

The demo has three parts: VIP working, how to add your own test, and what it looks like when that test fails and then passes.

## What you need

- A Connect server that is **not production**. A full VIP run publishes temporary content and removes it afterwards.
- An account on it that can publish. An administrator account is best: some of VIP's own checks need one.
- A Connect API key for that account. In Connect, open the menu under your name and choose **Manage Your API Keys**.
- Python on the server, in a version close to the one on your laptop.
- `uv` and Quarto on your laptop. Quarto builds the report.

## Set up (the day before)

Run everything from this folder.

1. Install the tools:

   ```bash
   uv tool install --upgrade posit-vip --with shiny
   uv tool install rsconnect-python
   vip install
   ```

2. Save the server and your API key. This keeps the key off the screen and out of your shell history:

   ```bash
   read -rsp "Connect API key: " K && echo
   rsconnect add --name demo --server https://connect.example.com --api-key "$K"; unset K
   ```

3. Deploy the working app, and note the **Direct content URL** and the ID in it:

   ```bash
   rsconnect deploy shiny -n demo --title "Dummy sales app" app/
   ```

   Don't add `--entrypoint`. It stops this kind of Shiny app from starting.

4. Copy the settings file, then edit `vip.toml` with your server address and how people sign in:

   ```bash
   cp vip.example.toml vip.toml
   ```

   `provider` matters. If the server uses single sign-on and this says `password`, two of VIP's sign-in checks fail.

5. Tell the test where the app is. Do this in each new terminal:

   ```bash
   export VIP_APP_URL="https://connect.example.com/content/<id>/"
   ```

6. Do a full practice run, and sign in when the window opens:

   ```bash
   vip verify --config vip.toml --interactive-auth --extensions ./tests
   ```

   This took about 5 minutes on our server without the slow check below, and 12 with it. If Connect has many versions of R and Python, `test_connect_system_checks` can run past VIP's 5-minute limit and fail. To leave it out, add `--filter "not test_connect_system_checks"`.

   Fix anything else that fails before the day. Skipped checks are fine: they cover features you haven't listed in `vip.toml`.

## Just before you start

- Run the short version below once. It signs you in, and VIP remembers that for up to 4 hours, so no sign-in window opens during the demo. **Stay in this folder:** VIP saves the sign-in per folder, so running it from another one asks you to sign in again.
- Open the dashboard in a browser tab, and the saved reports in two more.
- Make the terminal text bigger, and close anything with real customer data in it.

## Run the demo

A full run is too long to watch live. This short version runs some of VIP's own checks and the app test:

```bash
vip verify --config vip.toml --interactive-auth --extensions ./tests \
  --filter "test_auth or test_ssl or test_https or test_sales_dashboard"
```

1. **Show VIP working.** Run the short version (about 20 seconds) and point out VIP's own checks as they pass.
2. **Show the app.** Say it's a dummy with made-up numbers. Pick West, look at the total ($97,950), and download the report. Then say that in real life you'd pick an app that represents your real workloads.
3. **Show the test.** Open `tests/test_app.feature`, then `tests/test_app.py`. Point out `--extensions ./tests` in the command.
4. **Break it.** In real life, something in an upgrade could do this. Here, we rename a column in the data. Deploying takes a minute or two, so talk through step 3 while it runs:

   ```bash
   cp broken/sales.csv app/sales.csv
   rsconnect deploy shiny -n demo --app-id <id> --title "Dummy sales app" app/
   ```

   Refresh the dashboard: the page loads, but the total is an error.
5. **Run it again.** VIP's own checks pass and `test_sales_dashboard` fails.
6. **Show the report:**

   ```bash
   vip report --open
   ```

7. **Fix it and run it once more,** so you end on a pass:

   ```bash
   git checkout app/sales.csv
   rsconnect deploy shiny -n demo --app-id <id> --title "Dummy sales app" app/
   ```

To save time, deploy the app twice beforehand, once working and once broken, as two separate items. Then "breaking it" is just changing `VIP_APP_URL`.

## If something goes wrong

| What you see | What to do |
|---|---|
| A sign-in window opens mid-demo | The saved sign-in ran out, or you're in a different folder. Sign in, and it carries on. |
| `test_connect_login_ui` fails | Check `provider` in `vip.toml`. |
| The app test is skipped | `VIP_APP_URL` isn't set in this terminal. |
| `No module named 'shiny'` | Reinstall with `uv tool install --upgrade posit-vip --with shiny`. |
| A `test_deploy_...` check fails with `ReadTimeout` | The server was slow to answer. Run VIP again. This happened to us once. |
| The server is slow or down | Use the saved reports in `reports/`. |

## Afterwards

- Delete the dashboard from Connect.
- Run `vip cleanup --connect-url https://connect.example.com` to remove anything VIP left behind.
- Run `rsconnect remove --name demo`, and delete the API key in Connect if you made it only for this.
