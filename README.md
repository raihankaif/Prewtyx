# Prewtyx

**Version:** `1.7.1` | **Publisher:** Raihan Kaif | **Platform:** Android

---

## 1. Overview & Short Summary

**Prewtyx** is a minimalist, privacy-focused, ad-free Android WebView media wrapper built with Flutter and Material 3, featuring a dark-first cyberpunk/esports aesthetic.

It lets you open saved streaming sources inside a locked-down in-app browser without installing untrusted third-party APKs, keeping navigation contained with built-in ad/tracker blocking, cross-domain redirect protection, multi-item `Last Seen` progress bookmarks, and local backup/restore.

---

## 2. Download Button

<!-- Swap ./release/app-release.apk with your GitHub Release asset URL before publishing -->
[![Download Prewtyx APK](https://img.shields.io/badge/Download-Prewtyx%20v1.7.1%20APK-6750A4?style=for-the-badge&logo=android&logoColor=white)](./release/app-release.apk)

> Direct APK path: [`./release/app-release.apk`](./release/app-release.apk)

---

## 3. Screenshots

| Home | Last Seen | Settings | Fullscreen Player |
| :---: | :---: | :---: | :---: |
| *Screenshot coming soon* | *Screenshot coming soon* | *Screenshot coming soon* | *Screenshot coming soon* |

---

## 4. Platforms & Features

**Supported Platform:** Android (Flutter / Material 3)

- **Privacy & Lockdown Guardrails:** Zero harmful permissions (`INTERNET` only), no external Chrome/browser hijacking, downloads disabled, and camera/microphone access blocked.
- **Ad-Shield Engine:** Built-in network/domain/URL ad and tracker blocking with surrogate stubs and scoped cosmetic CSS hiding, plus a recent blocked hosts log in Settings.
- **Domain Guard:** Cross-domain redirect protection with a `Block` / `Allow Once` Material 3 dialog (or strict silent blocking) that never overwrites saved sources.
- **Preloaded Default Sources (`link.txt`):** Ships with the 9 curated sources in serial order (`MovieBoxHD`, `MovieLinkBD`, `HDHub4u`, `ShemarooMe`, `FlixHub`, `MovieHaat`, `MovieMazic`, `FTPBD`, `Viki`), with full add, edit, delete, and search support.
- **Auto-Favicon & Custom Logo Override:** Automatically discovers site favicons from HTML or `/favicon.ico` when adding a URL, with an optional custom `Logo URL` override.
- **Multi-Item `Last Seen` History:** Dedicated `Last Seen` tab persisting up to 40 deduplicated bookmarks (URL + optional episode/timestamp label) for one-tap resume.
- **Auto-Rotating Fullscreen Playback:** Entering HTML5/player fullscreen automatically locks landscape orientation and immersive mode, restoring portrait and system UI on exit.
- **Localization & Theming:** Live language switching across **English (`en`)**, **Bangla (`bn`)**, and **Japanese (`ja`)**, plus Dark/Light mode and Material 3 Accent Color presets (including Soft Pink).
- **Local Backup & Restore:** Format-agnostic JSON `Import Sources` / `Export Sources` via Android Storage Access Framework (no broad storage permissions).

---

## 5. How It Works

### Usage
1. **Browse Sources:** Tap any source card on **Home** (or use the collapsible search bar) to open it inside the locked-down WebView, or add your own in the **Add** tab.
2. **Save & Resume via Last Seen:** While watching, tap the bookmark icon in the WebView top bar to save the current URL and an optional episode/timestamp label, then resume anytime from the **Last Seen** tab.
3. **Fullscreen Playback:** Tap the video player's native fullscreen button to automatically rotate into landscape immersive mode; exit fullscreen or press Back to return cleanly.

### Local Build & Verification Workflow
```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

---

## 6. Social Media

- **GitHub:** [https://github.com/raihankaif](https://github.com/raihankaif)
- **Instagram:** [https://instagram.com/raihan_kaif](https://instagram.com/raihan_kaif) (`@raihan_kaif`)

---

## 7. Support / Donation

Prewtyx is free and open-source with no ads or in-app donation prompts. If you would like to support development or reach out regarding the project, contact **Raihan Kaif** on Instagram:

- **Instagram:** [@raihan_kaif](https://instagram.com/raihan_kaif)
- **Payment / Sponsorship Link:** `[Add payment or sponsorship URL here if applicable]`
