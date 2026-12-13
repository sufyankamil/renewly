# Screenshot plan

Screens are named by their wireframe ID in [`docs/wireframes/index.html`](../wireframes/index.html).
Capture from a release build on simulators/emulators with the sample data below, never with
real personal data.

## Sizes

### App Store

The Runner target is built for iPhone **and iPad** (`TARGETED_DEVICE_FAMILY = "1,2"`), so both
sets are required. App Store Connect scales the largest size down for smaller devices.

| Set | Required | Size (portrait) | Simulator |
|---|---|---|---|
| iPhone 6.9" | Yes | 1320 × 2868 (or 1290 × 2796) | iPhone 17 Pro Max |
| iPad 13" | Yes, while iPad stays enabled | 2064 × 2752 (or 2048 × 2732) | iPad Pro 13-inch (M5) |

1 to 10 screenshots per set and language; plan for 8. PNG or JPEG, no alpha, no rounded
corners. An optional 15–30 s app preview video can come later.

If iPad layouts aren't ready, the alternative is to make 1.0 iPhone-only
(`TARGETED_DEVICE_FAMILY = 1`). Reviewers still run iPhone-only apps on iPad in compatibility
mode, so the app must work there either way. Also untick **Mac (Designed for iPad)**
availability in App Store Connect unless it's been tested on a Mac.

### Google Play

| Set | Required | Size |
|---|---|---|
| Phone | 2–8 (8 planned) | 1080 × 1920 or larger, 9:16, PNG or JPEG, no alpha |
| 7" and 10" tablet | Optional (needed for tablet featuring) | e.g. 1200 × 1920 and 1600 × 2560 |
| Feature graphic | Yes | 1024 × 500 (see [`listing.md`](listing.md)) |

## The eight screens

Order matters: the first three show up in search results.

| # | Screen | State to capture | Caption (EN) | Caption (AR) |
|---|---|---|---|---|
| 1 | `s-home` | A week strip with 2–3 items due soon, one overdue-looking item in "Needs attention" | Never miss a renewal again | لن يفوتك أي تجديد بعد اليوم |
| 2 | `s-subs` | 6 subscriptions, monthly total visible, one trial ending soon | Know what you pay each month | اعرف ما تدفعه كل شهر |
| 3 | `s-sub-detail` | A subscription with "Subscribed via", card label and cancel steps filled in | And exactly how to cancel | وكيف تلغي بالضبط |
| 4 | `s-doc-detail` | A passport with expiry date, reminder chips and "Original kept in: Home safe" | Know where the original is | اعرف أين تحفظ الأصل |
| 5 | `s-review` | The review screen after a scan of a sample warranty card, fields suggested | Scan it, check it, done | امسح، راجع، انتهيت |
| 6 | `s-add` | The add form with the reminder choices open (30, 7 and 1 days before) | Reminded when you choose | تذكير في الوقت الذي تختاره |
| 7 | `s-vault` | Documents grouped by person, a few with scan thumbnails | Your scans stay on your phone | مسوحاتك تبقى على هاتفك |
| 8 | `s-family` | A family of 3 with a few shared items | Share chosen items with family | شارك ما تختاره مع عائلتك |

Arabic screenshots are taken with the device language set to Arabic, so the layout is right to
left, with Arabic sample data. If time is short, localize 1–4 and reuse English 5–8.

Captions sit above the device frame on the brand background (see the light tokens in
`website/src/styles.css`), large and short. Keep the status bar clean:

```bash
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
```

On Android, use the emulator's demo mode (`adb shell settings put global sysui_demo_allowed 1`,
then the `com.android.systemui.demo` broadcasts).

## Sample data

Fictional, generic, and free of other companies' brands (Guideline 5.2.1):

- People: Sara (you), Omar, Lina
- Documents: Passport (Sara), expires in 5 months, kept in "Home safe"; Residence visa (Omar),
  in 23 days; Car insurance, in 2 months; Driving licence (Sara), in 1 year
- Warranties and receipts: Washing machine warranty, 14 months left, receipt scanned;
  Laptop receipt
- Subscriptions (generic names, no logos): Music plan 10.99/month, Video streaming
  15.49/month (trial ends in 3 days), Cloud storage 2.99/month, Gym membership 49/month,
  News 4.99/month, Phone plan 25/month. Currency: the device locale's (USD for English, AED for
  Arabic)
- Family: "Kamil household", 3 members, sharing the car insurance and the gym membership
- Card labels like "Visa ending 4821" are fine (they're labels, AGENTS.md §6); never type a full
  card or document number

Create the data in a dedicated simulator, not on a phone with real data. A small debug-only seed
or an `integration_test` that drives the app and calls `takeScreenshot` would make this
repeatable; that's a possible follow-up, not part of 1.0.
