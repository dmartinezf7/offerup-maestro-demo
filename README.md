# OfferUp Android smoke demo (Maestro)

Automated UI tests for the OfferUp Android app (`com.offerup`), written as [Maestro](https://maestro.mobile.dev) flows and run on an Android emulator.

This is an independent portfolio project. It is not affiliated with or endorsed by OfferUp.

## The demo

Five flows follow a shopper from the home feed to a listing's asking price.

| 1. App opens to the home feed | 2. Browse a category | 3a. Type "PlayStation 5" |
|---|---|---|
| ![Home feed](docs/01_home_feed.jpg) | ![Video games and Consoles listings](docs/02b_category_results.jpg) | ![Search term entered](docs/03a_search_term_entered.jpg) |
| **3b. Results match the search** | **4. Open a listing** | **5. Listing shows an asking price** |
| ![Search results](docs/03b_search_results.jpg) | ![Listing details](docs/04_listing_details.jpg) | ![Asking price](docs/05a_asking_price.jpg) |

The search location and seller details are masked in these screenshots.

## What is tested

| Flow | Checks |
|---|---|
| `01_app_launch_home` | Search bar, location, For sale / Services / Jobs tabs, listings and bottom navigation are visible |
| `02_browse_category` | Electronics & Media expands, and Video games & Consoles shows listings |
| `03_search_playstation_5` | The search field takes focus and text, and the results header and listings show the term |
| `04_open_listing_details` | A matching listing opens with its title, location and seller |
| `05_listing_asking_price` | The price is in a valid `$` format, and Back returns to the results |

`subflows/` holds the shared steps, and `config.yaml` sets the run order.

## Run it yourself

You need:

- Maestro 2.14 or newer, and Java 17 or newer
- Android SDK platform-tools 37.0.4 or newer (37.0.3 caused "device offline" errors)
- An Android emulator with Google Play. These flows were built on a Pixel 7 with Android 16 (API 36).
- OfferUp installed from the Play Store, with its first-run setup completed once: any US zip code, notifications not allowed, any interests. No OfferUp account is needed.

Start the emulator, then:

```
git clone https://github.com/dmartinezf7/offerup-maestro-demo.git
cd offerup-maestro-demo
maestro test .
```

`demo.bat` is a one-click Windows version that also starts the emulator and opens an HTML report. It expects an emulator named `Pixel_Play_API_36` and Maestro in `C:\maestro\bin`, so edit those if yours differ.

The flows run against the live app, so listings and prices change between runs, and an app update can break a flow.

See also: [OfferUp web smoke demo (Playwright)](https://github.com/dmartinezf7/offerup-playwright-demo)
