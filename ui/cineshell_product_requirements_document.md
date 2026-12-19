# CineShell — Product Requirements Document (PRD)

## 1. Product Overview & Goals
- **Purpose:** Lightweight, privacy-first Android WebView application where users can add and watch their own default and custom movie site URLs without installing untrusted third-party APKs.
- **Design System:** Material 3 (M3) — dark-first cinema palette with optional Light mode, tonal surfaces, crisp hairline borders, and clean navigation.
- **Architecture:** WebView-first with built-in domain/CSS ad blocking (no Chrome extension runtime, no cloud sync, no user accounts).

## 2. Security, Permissions & Lockdown Policy
- **Zero Harmful Permissions:** `AndroidManifest.xml` must NOT request camera, microphone, storage/files, location, or contacts permissions.
- **No External Browser / Popup Hijack:** Clicking ads or popups never auto-opens Chrome or any external browser.
- **Download Lock:** Manual and background file downloads inside the app are completely disabled.
- **Source Immutability:** Temporary redirects or navigation never overwrite previously saved source lists or the selected source.
- **Cross-Domain Guard:**
  - When **Cross-Domain Popup Prompt** is ON: show an in-app `Block` / `Allow Once` confirmation dialog comparing the Saved Source host vs. Target Host.
  - When OFF: strict lock blocks cross-domain navigation silently.
- **No Custom Video Overlay:** In-page and fullscreen playback use the website's own native HTML5 video controls without custom pause/volume overlays.

## 3. Navigation & UI Architecture
- **3-Item Bottom Navigation Bar:** `Home`, `Add`, `Settings`.
  - **Home:** Bottom navbar always visible.
  - **WebView Player:** Bottom navbar optional, controlled by `Show Navbar in WebView` in Settings.
  - **Fullscreen Video:** System bars and bottom navbar both hide; press Back to exit fullscreen.
- **English-Only UI Copy:** All UI labels, cards, menus, and dialogs use English copy (no bilingual slash text). Language switching lives strictly in Settings.

## 4. Screen Specifications
1. **Home — Source List**
   - **Top App Bar:** App name (`CineShell`) with tappable `"Made by Raihan Kaif"` Instagram credit link directly underneath. Optional compact search/filter bar below the security status strip.
   - **Unified Source List:** Default and custom sources appear in a single unified list with no `Default`/`Custom` badges or separate sections. All sources can be edited or deleted.
   - **Clean Source Cards:** Each card displays only the fixed `48×48` cropped logo, source name, and a three-dot (`⋮`) overflow menu (`Edit`, `Delete`) — no URL subtitle.
2. **Add Source Sheet**
   - Modal bottom sheet with `48×48` logo crop preview, `Source Name`, `Movie Site URL`, `Logo URL`, `Cancel`, and `Save Source`.
3. **WebView Player & Fullscreen Player**
   - Top bar with back button, lock icon + source name, current path, navbar toggle, and fullscreen button.
   - Native site HTML5 player with Ad-Shield cosmetic hiding.
4. **Cross-Domain Guard Dialog**
   - Material 3 alert dialog showing `Saved Source` vs. `Target Host`, source immutability note, `Block`, and `Allow Once`.
5. **Settings**
   - **Appearance & Language:** `Dark Theme` switch and `Language` segmented selector supporting **English**, **Bangla**, and **Japanese**.
   - **WebView & Domain Guard:** `Show Navbar in WebView`, `Cross-Domain Popup Prompt`, `Ad-Shield`, and `Recent Blocked Hosts` counter/log.
   - **Backup & Restore:** Format-agnostic `Import` and `Export` actions for local source list backup/restore (exact file format to be finalized later).
   - **Developer Credits Footer:** `"Made by Raihan Kaif"` with clickable **GitHub** and **Instagram** links. No Donate button or section.
