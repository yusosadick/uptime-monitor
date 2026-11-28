# uptime-monitor

An outside uptime check for a few public websites. It runs on GitHub Actions every 10 minutes, so it still
works when the server it watches is down.

- **What:** each URL in [`urls.txt`](urls.txt) is fetched with a browser user agent. A site counts as down
  only after 3 failed attempts, 20 seconds apart.
- **Alerts:** when a site is down the run fails, and GitHub emails the repository owner. The run also opens one
  issue labelled `outage`. While it stays open, a new comment is added only when the set of failing sites
  changes. The issue closes itself on the first all-OK run.
- **Run it by hand:** Actions → uptime → Run workflow, or `gh workflow run uptime.yml`. To test the alert path, tick
  `test_alert` (`gh workflow run uptime.yml -f test_alert=true`): it adds a check that always fails. The next normal
  run closes the test issue.
- **Add a site:** add a line `<name> <url> [expected-status]` to `urls.txt`.

Limits: GitHub can start scheduled runs a few minutes late, and it only sends email (no SMS). For SMS or phone
alerts, add a free UptimeRobot account (that needs the owner to sign up).

This repository contains public URLs only: no secrets, tokens or server addresses.
