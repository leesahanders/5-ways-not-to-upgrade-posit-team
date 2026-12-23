# Saved VIP reports

Two real VIP runs against a staging Connect server on 2026-12-23, saved as a fallback for a live demo. Download or clone the folder, then open `index.html` in a browser. There's also a PDF of each.

| Report | What it shows |
|---|---|
| [`fail/`](fail/) | The dashboard's data has a renamed column. VIP's own checks pass, and the dashboard test fails. |
| [`pass/`](pass/) | The data is fixed. The dashboard test passes and nothing fails. |

- The server address and other private details were replaced with examples such as `connect.example.com`.
- Seven checks are skipped in each, because they cover features we didn't set up in `vip.toml`.
- One check was left out: `test_connect_system_checks`. That server has so many versions of R and Python that the check ran past VIP's 5-minute limit.
