# Eros-Sex

**Open-source, privacy-first intimacy calendar & tracker for iOS (Native SwiftUI)**

<p align="left">
  <strong>English</strong> | <a href="README_zh.md">简体中文</a>
</p>

[![Build Unsigned IPA](https://github.com/Phinsin666/Eros-Sex/actions/workflows/build-ipa.yml/badge.svg)](https://github.com/Phinsin666/Eros-Sex/actions/workflows/build-ipa.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-E58C9D.svg)](LICENSE)
[![Platform: iOS 16+](https://img.shields.io/badge/iOS-16.0%2B-9D7CD8.svg)]()

**Eros-Sex** is an open-source, pure native SwiftUI iOS app for privately tracking your intimate life and wellness habits. Built with **zero third-party dependencies** and **100% local on-device storage** — no servers, no analytics, no tracking.

## Features

- **Intimacy Calendar**: Minimalist dark-mode aesthetic with Morandi rose & velvet violet accents. Monthly calendar indicators distinguish **Couple** and **Solo** entries, paired with a monthly summary strip (total count, average duration, average rating, and orgasm rate).
- **Detailed Dual-Mode Logging**:
  - **Couple Mode**: Track partner, date & duration, location, protection/contraception, multiple positions, initiator, finish details, accessories/mood enhancers, orgasm counts for both partners, post-session mood, 5-star rating, notes, and private local photos ("Sweet Moments").
  - **Solo Mode**: Log solo sessions with media usage, accessories/methods, orgasm count, mood, and rating.
  - **Quick Templates**: Save and apply reusable presets in one tap.
- **Breathing Glow Timer**: Built-in live session timer that automatically fills start time and duration into a new entry when finished.
- **Analytics & Insights (Swift Charts)**: Filter by Week / Month / Year / All to explore frequency trends, active time-of-day distribution, favorite locations, positions, protection breakdown, and per-partner stats.
- **Privacy & Security**:
  - **Face ID / Touch ID + 4-digit passcode lock**.
  - **Automatic blur shield** when switching apps in the background.
  - **Discreet Mode** to replace sensitive headers with subtle everyday journal wording.
  - **One-tap JSON Backup & Restore** via the iOS share sheet and Files app.

---

## Download & Sideload (IPA)

1. Download the latest `Eros-Sex-unsigned.ipa` from the [Releases](https://github.com/Phinsin666/Eros-Sex/releases) page.
2. Sideload and sign it onto your iPhone using your preferred tool:
   - **TrollStore**, **AltStore**, **SideStore**, **Sideloadly**, **ESign**, or **Feather**.

## Build from Source

### Option 1: GitHub Actions (No Mac/Xcode required)
Fork this repository and trigger the **Build Unsigned IPA** workflow under the **Actions** tab to generate `Eros-Sex-unsigned.ipa` in ~1 minute.

### Option 2: Local macOS Build (Xcode 16+)
```bash
chmod +x build_ipa.sh
./build_ipa.sh
```
The unsigned IPA will be generated at `dist/Eros-Sex-unsigned.ipa`.

## Privacy & Disclaimer

- This app makes **zero network requests** and includes **no third-party SDKs**. All records and photos remain strictly inside your device's local sandbox.
- Please regularly back up your data via **Settings → Export JSON Backup** before reinstalling or re-signing the app.

## License

MIT License © 2026 [Phinsin666](https://github.com/Phinsin666)
