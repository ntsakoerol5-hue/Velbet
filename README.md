# VelaBet

**VelaBet — Play the moment.** A responsive, installable web prototype featuring an original crash-style mini-game called **Vela Flight**, a sample sportsbook interface and a local demo activity ledger.

## What is included

- **Vela Flight:** animated flight path, real-time multiplier, countdown, two virtual-credit bet slots, manual cash-out and auto cash-out.
- **Sports arena:** fictional sample fixtures, selectable sample odds, multi-selection demo slip and estimated return calculator.
- **Game lounge:** game catalogue with Vela Flight and sports navigation plus clearly marked concept previews.
- **Activity:** local virtual-credit activity log and reset control.
- **Admin preview:** local-only game availability toggles and simulated round controls at `admin.html`.
- **Mobile-first interface:** responsive navigation, PWA manifest, app icon and service-worker caching.
- **Age notice and responsible-play messaging.**

## Run the prototype

Open `index.html` in a browser, or serve this folder with a static web server. For service-worker caching and PWA installation, use HTTPS or localhost.

## Publish on GitHub Pages

This repository includes a GitHub Actions workflow at `.github/workflows/pages.yml`.

1. Open the repository **Settings → Pages**.
2. Set the build and deployment source to **GitHub Actions**.
3. Check the **Actions** tab and wait for the Pages workflow to finish successfully.
4. Open the published URL shown by the workflow deployment.

The expected project URL for this repository is `https://ntsakoerol5-hue.github.io/Velbet/`, once GitHub Pages has been enabled and deployment succeeds.

## Important: demo-only boundary

This is a front-end prototype, not a live bookmaker or licensed gambling operation.

- All fixtures, odds, rounds, balances and results are simulated.
- Virtual credits have no cash value.
- There are no deposits, withdrawals, payment processing, cash prizes or real-money wagers.
- There is no player login, connected production database or secured production admin console.
- The admin page is a public local preview and must not be used to manage real users or funds.
- The demo activity and wallet are stored in page memory and reset when the page is refreshed.
- A sports demo slip is recorded as open for interface testing; it is not settled against live events.

Do not add real-money functionality unless qualified South African legal counsel and the relevant provincial gambling regulator have confirmed the required licence, game classification, approvals and operating permissions in writing. Technical development does not itself provide legal permission to operate.

## Technology

Vanilla HTML, CSS and JavaScript. No build step or framework required. PWA manifest and service worker included.
