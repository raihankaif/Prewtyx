# Ad Blocker Architecture & Coverage Reference (`ads/`)

This document summarizes how the bundled extension in `ads/` (**uBlock Origin v1.77.4**, Manifest V2) blocks ads, hides/collapses ad containers with CSS, and which filter lists, ad networks, and domains it covers. Use this as a reference when designing and building ad-blocking features in the app.

---

## 1. How It Blocks Ads (Network & Script Pipeline)

The extension uses a multi-stage request, header, and script-filtering pipeline rather than a single blocking mechanism:

1. **Request Interception (`js/traffic.js` -> `onBeforeRequest`, `js/pagestore.js` -> `filterRequest`):**
   - Builds a `FilteringContext` (`fctxt`) from each `webRequest` and checks if the tab/document is whitelisted (`isTrusted`).
   - Checks `netFilteringCache` first for cacheable resource types, then evaluates rules in strict precedence order:
     1. **Dynamic URL filtering** (`sessionURLFiltering`)
     2. **Dynamic hostname/type filtering** (`sessionFirewall`, when `advancedUserEnabled` is true)
     3. **Static network filtering** (`staticNetFilteringEngine.matchRequest(fctxt)` — compiled from active filter lists into tries/regexes)
   - Also handles CNAME uncloaking exceptions (`shouldExceptCname`) and `clickToLoad`.
   - **Blocking / Redirecting actions:**
     - **Cancel:** Returns `{ cancel: true }` to abort the network request.
     - **Surrogate Redirect (`js/redirect-engine.js`):** For blocked scripts/media/pixels that would otherwise break page scripts or trigger anti-adblock checks, redirects the request to a local no-op or stub file in `web_accessible_resources/` (`{ redirectUrl }`).
     - **URL Cleaning:** For non-blocked requests, strips tracking query parameters (`filterQuery`), applies `transformURL`, or skips redirector wrappers (`urlSkip`).

2. **Response & Header Filtering (`js/traffic.js` -> `onHeadersReceived`, `onResponseStarted`):**
   - Evaluates `httpheaderFilteringEngine` and `htmlFilteringEngine` (`htmlResponseFilterer`) to strip inline `<script>` ad/tracking blocks from HTML responses before parsing.
   - Injects Content-Security-Policy (`injectCSP`) and Permissions-Policy (`injectPP`) headers, and foils oversized media (`foilLargeMediaElement`).

3. **Scriptlet Injection (`js/scriptlet-filtering.js`, `js/resources/`):**
   - Applies `#+js(...)` rules to inject defensive scriptlets (e.g., `set-constant`, `prevent-fetch`, `prevent-xhr`, `json-prune`, `object-prune`, `nobab`, `noeval`, `spoof-css`) that neutralize first-party ad loaders and anti-adblock detectors.

---

## 2. How It Hides & Collapses Ads with CSS

Cosmetic filtering and placeholder collapsing are driven by `js/contentscript.js` and `js/cosmetic-filtering.js`:

1. **User-Origin Stylesheets (`display:none!important;`):**
   - `vAPI.hideStyle` is defined as `'display:none!important;'`.
   - Rules are injected via `vAPI.userStylesheet` -> `vAPI.tabs.insertCSS(..., { cssOrigin: 'user' })` (`js/vapi-background.js`). Because they use `user` origin, **page scripts and author CSS cannot override them**.

2. **Three Layers of Cosmetic Filtering:**
   - **Specific Cosmetic Filters (`retrieveSpecificSelectors`):** Matches exact hostnames, entity wildcards, or regex hostnames and injects `{display:none!important;}` rules at `document_start`.
   - **Generic Cosmetic Filters (`retrieveGenericSelectors` + `domSurveyor`):** `domWatcher` (`MutationObserver` on `childList` + `subtree`) detects newly added DOM nodes. `domSurveyor` extracts element IDs/classes and queries `CosmeticFilteringEngine` (`lowlyGeneric` / `highlyGeneric` buckets) to inject matching generic hiding selectors.
   - **Procedural Cosmetic Filters (`domProceduralFilterer`):** Evaluates extended selectors that standard CSS cannot express (e.g., `:has-text()`, `:upward()`, `:xpath()`, `:matches-css()`), converting them to declarative CSS where possible or hiding matched elements in JS.

3. **Collapsing Blocked Network Placeholders (`domCollapser` in `js/contentscript.js`):**
   - Monitors `img`, `embed`, `object`, and `iframe` elements (including `src` attribute mutations and `error` events).
   - Queries the background (`getCollapsibleBlockedRequests`) to check if an element's `src` was blocked by network filtering.
   - Stamps matched elements with a random attribute token (`getCollapseToken()`) and injects a user stylesheet rule:
     ```css
     [<random-token>]
     {display:none!important;}
     ```
   - This ensures blocked ad `<iframe>` and `<img>` slots collapse to zero height/width instead of leaving blank boxes or broken-image icons.

---

## 3. Does It Block All Ad Networks or Only Specific Lists/Rules?

- **Rule-based, NOT universal:** The extension does **not** automatically detect or block unknown ad networks heuristically. It only blocks, redirects, or hides requests and elements that match its **loaded filter lists, dynamic rules, or custom user filters**.
- **Broad out-of-the-box coverage:** Even though it is strictly list/rule-driven, the **default-enabled bundled lists** contain **83,415+ unique base domains** across EasyList/EasyPrivacy/uBlock lists, **3,559 hostnames** in Peter Lowe's list, and **112,941 domain rules** in URLhaus—covering the vast majority of mainstream global ad networks, trackers, and malware domains.
- **Optional lists (`OFF` by default):** Regional language lists, AdGuard lists, and annoyance/cookie-banner lists are declared in `assets/assets.json` with `"off": true` and have no local files bundled; enabling them fetches them from remote CDNs/URLs.

---

## 4. Bundled & Configured Filter Lists (`assets/assets.json`)

### Default-Enabled (Bundled Locally)

| List ID | Title | Local File | Lines | `\|\|domain` Rules | Cosmetic Rules | Scriptlets | Exceptions (`@@`) |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| `ublock-filters` | uBlock filters – Ads | `assets/ublock/filters.min.txt` | 26,429 | 3,217 | 17,549 | 9,683 | 1,854 |
| `ublock-privacy` | uBlock filters – Privacy | `assets/ublock/privacy.min.txt` | 2,225 | 751 | 390 | 356 | 10 |
| `ublock-badware` | uBlock filters – Badware risks | `assets/ublock/badware.min.txt` | 5,114 | 4,207 | 144 | 23 | 2 |
| `ublock-quick-fixes` | uBlock filters – Quick fixes | `assets/ublock/quick-fixes.min.txt` | 458 | 56 | 297 | 199 | 22 |
| `ublock-unbreak` | uBlock filters – Unbreak | `assets/ublock/unbreak.min.txt` | 2,885 | 572 | 621 | 316 | 1,283 |
| `easylist` | EasyList | `assets/thirdparties/easylist/easylist.txt` | 79,333 | 52,053 | 24,863 | 0 | 751 |
| `easyprivacy` | EasyPrivacy | `assets/thirdparties/easylist/easyprivacy.txt` | 57,291 | 52,428 | 41 | 34 | 855 |
| `plowe-0` | Peter Lowe's Ad and tracking server list | `assets/thirdparties/pgl.yoyo.org/as/serverlist` | 3,573 | *(hosts format: 3,559 entries)* | 0 | 0 | 0 |
| `urlhaus-1` | Online Malicious URL Blocklist | `assets/thirdparties/urlhaus-filter/urlhaus-filter-online.txt` | 112,947 | 112,941 | 0 | 0 | 0 |

*(Internal supporting assets also bundled: `assets/assets.json`, `assets/thirdparties/publicsuffix.org/list/effective_tld_names.dat`, `assets/ublock/badlists.txt`.)*

### Optional / Disabled by Default (`"off": true` in `assets/assets.json`, fetched remotely if enabled)

- **Ads:** `adguard-generic`, `adguard-mobile`, `ublock-experimental`
- **Privacy / Security:** `adguard-spyware-url`, `block-lan`, `curben-phishing`, `dpollock-0` (Dan Pollock's hosts file)
- **Annoyances / Cookies / Social:** `adguard-cookies`, `ublock-cookies-adguard`, `fanboy-cookiemonster`, `ublock-cookies-easylist`, `adguard-social`, `fanboy-social`, `fanboy-thirdparty_social`, `adguard-popup-overlays`, `adguard-mobile-app-banners`, `adguard-other-annoyances`, `adguard-widgets`, `easylist-annoyances`, `easylist-chat`, `fanboy-ai-suggestions`, `easylist-newsletters`, `easylist-notifications`, `ublock-annoyances`
- **Regional Lists (`group=regions`):** 38 regional/language lists (`ALB-0`, `ara-0`, `BGR-0`, `CHN-0`, `CZE-0`, `DEU-0`, `EST-0`, `FIN-0`, `FRA-0`, `GRC-0`, `HRV-0`, `HUN-0`, `IDN-0`, `IND-0`, `IRN-0`, `ISL-0`, `ISR-0`, `ITA-0`, `JPN-1`, `KOR-1`, `LTU-0`, `LVA-0`, `MKD-0`, `NLD-0`, `NOR-0`, `POL-0`, `POL-3`, `ROU-1`, `RUS-0`, `RUS-1`, `spa-0`, `spa-1`, `SVN-0`, `SWE-1`, `THA-0`, `TUR-0`, `UKR-0`, `VIE-1`)

---

## 5. Major Ad Networks, Exchanges & Trackers Covered

Verified present in the default bundled lists (`easylist.txt`, `easyprivacy.txt`, `pgl.yoyo.org/as/serverlist`, `ublock/filters.min.txt`, `ublock/privacy.min.txt`):

- **Google Ad & Tag Ecosystem:**
  `doubleclick.net`, `googlesyndication.com`, `pagead2.googlesyndication.com`, `googleadservices.com`, `googletagservices.com`, `googletagmanager.com`, `google-analytics.com`, `adservice.google.com`, `imasdk.googleapis.com`, `2mdn.net`
- **Amazon / Meta / Microsoft / Yahoo:**
  `amazon-adsystem.com`, `assoc-amazon.com`, `aaxads.com`, `facebook.net`, `connect.facebook.net`, `bing.com`, `clarity.ms`, `ads.yahoo.com`, `advertising.com`, `yahoo.com`
- **Programmatic Exchanges, SSPs, DSPs & Header Bidding:**
  `adnxs.com` (AppNexus/Xandr), `rubiconproject.com`, `pubmatic.com`, `openx.net`, `criteo.com`, `criteo.net`, `adsrvr.org`, `casalemedia.com`, `indexww.com`, `bidswitch.net`, `smartadserver.com`, `adform.net`, `adroll.com`, `sharethrough.com`, `triplelift.com`, `sovrn.com`, `33across.com`, `prebid.org`
- **Publisher Ad Management & Video Ad Networks:**
  `mediavine.com`, `adthrive.com`, `raptive.com`, `ezoic.net`, `nitropay.com`, `teads.tv`, `spotxchange.com`, `springserve.com` *(plus `freestar_pubfig.js` surrogate in `web_accessible_resources/`)*
- **Native / Content Recommendation Widgets:**
  `taboola.com`, `outbrain.com`, `mgid.com`, `revcontent.com`, `zergnet.com`
- **Pop-under & Adult Ad Networks:**
  `popads.net`, `popcash.net`, `propellerads.com`, `exoclick.com`, `juicyads.com`, `trafficjunky.net`
- **Mobile In-App / Mediation Ad SDKs:**
  `applovin.com`, `unity3d.com`, `vungle.com`, `inmobi.com`, `chartboost.com`, `mopub.com`, `adcolony.com`, `fyber.com`, `tapjoy.com`
- **Analytics, Telemetry & Session Replay Trackers:**
  `scorecardresearch.com`, `quantserve.com`, `chartbeat.com`, `hotjar.com`, `mixpanel.com`, `segment.io`, `amplitude.com`, `sentry.io`, `newrelic.com`, `actonservice.com`, `branch.rocks`, `openapp.link`

### Bundled Surrogate Redirect Stubs (`web_accessible_resources/`)

Used when blocking a script directly would break site functionality or trigger adblock detection:
- **Ad Networks / Bidding:** `googlesyndication_adsbygoogle.js`, `googletagservices_gpt.js`, `doubleclick_instream_ad_status.js`, `google-ima.js`, `google-ima-dai.js`, `amazon_ads.js`, `amazon_apstag.js`, `adthrive_abd.js`, `freestar_pubfig.js`, `nitropay_ads.js`, `outbrain-widget.js`, `popads.js`, `popads-dummy.js`, `prebid-ads.js`
- **Analytics / Tagging / Anti-Adblock:** `google-analytics_analytics.js`, `google-analytics_ga.js`, `google-analytics_cx_api.js`, `google-analytics_inpage_linkid.js`, `googletagmanager_gtm.js`, `scorecardresearch_beacon.js`, `chartbeat.js`, `optimizely.js`, `piano-analytics.js`, `sensors-analytics.js`, `fingerprint2.js`, `fingerprint3.js`, `ampproject_v0.js`, `nobab2.js`, `nofab.js`, `noeval.js`, `noeval-silent.js`
- **No-Op Media & Assets:** `noop.js`, `noop.css`, `noop.html`, `noop.json`, `noop.txt`, `noop-0.1s.mp3`, `noop-0.5s.mp3`, `noop-1s.mp4`, `noop-vast2.xml`, `noop-vast3.xml`, `noop-vast4.xml`, `noop-vmap1.xml`, `1x1.gif`, `2x2.png`, `32x32.png`, `3x2.png`, `empty`

---

## 6. Key Takeaways for Building Our App

1. **Two-part blocking is essential:** Network request blocking (`||domain^` / hosts matching) stops ad payloads from downloading, while CSS hiding (`display: none !important;`) + placeholder collapsing removes empty ad boxes and first-party/inline ad containers.
2. **Use `EasyList` + `EasyPrivacy` + `Peter Lowe` + `uBlock filters` as the baseline ruleset:** These 4 default sources already cover the major global ad networks and trackers without needing all 38 regional lists enabled by default.
3. **Avoid breaking pages on blocked scripts:** Returning empty/no-op surrogates (like `noop.js` or `adsbygoogle` stubs) for critical ad/analytics script URLs prevents site JS errors and anti-adblock lockouts.
