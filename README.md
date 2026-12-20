# EcoPay

[![Flutter CI](https://github.com/jephtahmutore/ecopay/actions/workflows/main.yml/badge.svg)](https://github.com/jephtahmutore/ecopay/actions/workflows/main.yml)

EcoPay is a Flutter money app for Zimbabweans and their families across Southern Africa and the UK. Send money abroad with a transparent quote, pay out straight into an EcoCash wallet, buy airtime, pay school fees and bills directly, move money between your bank and mobile wallets, run a family savings club (mukando), and schedule monthly sends.

> Portfolio project by Jeddidah Jephtah Mutore. The backend is **simulated in memory** and every balance, person and transaction you see is **sample data**. Exchange rates are live from a public rates API.

## Screens

Captured automatically by CI from the web build on every push to `main`.

| Sign in | Lock screen | Home | Send money |
|---|---|---|---|
| ![](docs/screenshots/01_sign_in.png) | ![](docs/screenshots/02_lock_screen.png) | ![](docs/screenshots/03_home.png) | ![](docs/screenshots/04_send_money.png) |

| Quote to South Africa | EcoCash payout | Receipt and tracking | Airtime and data |
|---|---|---|---|
| ![](docs/screenshots/05_quote_to_south_africa.png) | ![](docs/screenshots/06_ecocash_payout.png) | ![](docs/screenshots/07_receipt_with_tracking.png) | ![](docs/screenshots/08_airtime.png) |

| Pay for home | Move money | Mukando savings club | Scheduled sends |
|---|---|---|---|
| ![](docs/screenshots/09_pay_bills.png) | ![](docs/screenshots/10_move_money.png) | ![](docs/screenshots/11_mukando_savings_club.png) | ![](docs/screenshots/12_scheduled_sends.png) |

| Activity | Insights | Profile and limits | Verify identity |
|---|---|---|---|
| ![](docs/screenshots/13_activity.png) | ![](docs/screenshots/14_insights.png) | ![](docs/screenshots/15_profile.png) | ![](docs/screenshots/16_verify_identity.png) |

## Features

**Sending money**
* **Transparent quotes**: amount sent, fee (USD 1.50 plus 2%, capped at USD 25), live exchange rate, total and amount received. Quotes lock the rate for 5 minutes.
* **Receive currencies**: USD to EcoCash (Zimbabwe), ZAR, ZMW, BWP, MWK and GBP
* **EcoCash payouts**: US dollars straight into an EcoCash wallet, with Econet number checks (077 and 078) and no exchange rate
* **Scam shield**: before sending, checks the name registered to the number, warns about new recipients and large amounts
* **Receipts with tracking**: every payment has a receipt with a status timeline and a copyable reference

**Everyday money**
* **Airtime and data** for Econet, NetOne and Telecel numbers
* **Pay for home**: pay school fees, electricity, groceries and medical bills directly instead of sending cash
* **Move money** between the EcoPay wallet, linked banks and mobile wallets
* **Mukando**: a family savings club with rounds, payout order, paid and pending members, reminders and contributions
* **Scheduled sends**: monthly sends that can also be sent early
* **Insights**: spending by category for the last 30 days and fees saved compared with a typical remittance fee
* **Offline mode**: bills and moves are queued and sent when the network returns

**Security and limits**
* **Sign in** with email and a 4 digit PIN; the session token is kept in secure storage (Keychain on iOS, EncryptedSharedPreferences on Android)
* **App lock**: asks for the PIN when you return to the app. **Five wrong PINs end the session**
* **KYC levels and limits**: basic accounts can send USD 300 per transfer and USD 500 a day; verified accounts USD 2,000 and USD 5,000. Limits are checked before a quote and again before sending, with a clear message and the amount left today
* **Identity verification**: full name, Zimbabwe national ID number (format checked) and ID and selfie photos raise the account to verified. The photo capture and the check itself are simulated

## How it is built

| Layer | Folder | What it does |
| --- | --- | --- |
| Screens | `lib/screens` | Home, activity, insights and profile tabs; send, airtime, bills, move money, mukando, scheduled sends, lock and verify identity screens |
| Design | `lib/theme`, `lib/widgets` | Dark glass theme (`BackdropFilter`), shared cards, buttons and the receipt sheet |
| State | `lib/state` | `AuthProvider` and `WalletProvider` (Provider package) |
| Services | `lib/services` | Exchange rates over HTTP (cached 10 minutes), authentication with secure storage, a simulated transfer backend |
| Models and data | `lib/models`, `lib/data` | Quote, transfer, activity, linked accounts, savings clubs, scheduled sends and the sample data |
| Demo links | `lib/demo.dart` | `?demo=1` opens a sample session without touching storage, plus links to each page (used for the screenshots) |

Design choices:

* **Money is stored in whole cents (`int`)**, never `double`, to avoid rounding errors.
* **Services are injected**, so they can be swapped for a real backend or mocked in tests.
* **Errors are explicit** (`ExchangeRateException`, `InsufficientFundsException`, `QuoteExpiredException`, limit and KYC messages) and shown in plain language.

## Tests

```bash
flutter test
```

* `money_and_fees_test.dart`: parsing, formatting and fee rules
* `quote_and_repository_test.dart`: quote maths, expiry and balance checks
* `exchange_rate_service_test.dart`: caching and error handling with a mocked HTTP client
* `ecocash_payout_test.dart`: Econet number checks and EcoCash payouts without a rate service
* `wallet_features_test.dart`: move money, bills, airtime, mukando, schedules, offline queue and app lock
* `kyc_and_limits_test.dart`: per transfer and daily limits, identity verification, PIN lockout and demo links
* `widget_test.dart`: sign in flow and form validation

CI runs analysis and the tests, builds the web app, captures the screenshots above with Playwright and builds an Android APK.

## Run it

```bash
flutter pub get
flutter test
flutter run                      # phone or emulator
flutter run -d chrome            # browser
```

To see the app with sample data straight away, open the web build with `?demo=1` (for example `http://localhost:8080/?demo=1#/`).

## Next steps

* Connect `TransferRepository` to a real REST API with OAuth 2.0 tokens
* A real KYC provider for identity checks, and biometric sign in
* Push notifications when a transfer is collected

## Author

Jeddidah Jephtah Mutore, software engineer. GitHub: [jephtahmutore](https://github.com/jephtahmutore)
