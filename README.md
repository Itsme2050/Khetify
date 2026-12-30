# 🌾 Khetify — Smarter Farming, Better Harvests

**A bilingual (English & Hindi) smart farming assistant built to bring crop advisories, weather intelligence, live APMC mandi prices, and farm task management to Indian farmers.**

[![Live Demo](https://img.shields.io/badge/Live%20Demo-khetify--five.vercel.app-2E7D32?style=for-the-badge&logo=vercel&logoColor=white)](https://khetify-five.vercel.app/)
[![GitHub Repository](https://img.shields.io/badge/GitHub-Itsme2050%2FKhetify-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Itsme2050/Khetify)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](#license)

---

## 📋 Table of Contents

- [Live Demo](#-live-demo)
- [Problem Statement](#-problem-statement)
- [Our Solution](#-our-solution)
- [Key Features & Implementation Status](#-key-features--implementation-status)
- [Screenshots Gallery](#-screenshots-gallery)
- [System Architecture](#-system-architecture)
- [Technology Stack](#-technology-stack)
- [Project Folder Structure](#-project-folder-structure)
- [AI Workflow](#-ai-workflow)
- [Offline Storage & Synchronization](#-offline-storage--synchronization)
- [Localization & Voice Capabilities](#-localization--voice-capabilities)
- [Installation & Local Setup](#-installation--local-setup)
- [Environment Variables & API Configuration](#-environment-variables--api-configuration)
- [Deployment Instructions (Vercel)](#-deployment-instructions-vercel)
- [Testing Instructions](#-testing-instructions)
- [Security & Privacy Considerations](#-security--privacy-considerations)
- [Current Limitations & Future Roadmap](#-current-limitations--future-roadmap)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🌐 Live Demo

- **Deployed Web Application:** [https://khetify-five.vercel.app/](https://khetify-five.vercel.app/)
- **Source Repository:** [https://github.com/Itsme2050/Khetify](https://github.com/Itsme2050/Khetify)

> **Architectural Note:** This repository contains **two separate implementations**:
> 1. A **Vanilla HTML/CSS/JavaScript Web App** (`web/`) backed by a Node.js proxy (`api/chat.js` on Vercel, `server.js` locally) — **this is what is deployed at the live URL**.
> 2. A **Flutter Multi-Platform App** (`lib/`) with native and Flutter Web entry points (`lib/main.dart`, `lib/main_web.dart`), kept in the same repository for mobile/cross-platform development. They do **not** share runtime code.

---

## 🎯 Problem Statement

Indian farmers face recurring operational challenges that directly impact crop yield and profitability:

1. **Delayed Disease Detection:** Fungal and bacterial infections (e.g., Wheat Yellow Rust, Tomato Early Blight) spread rapidly when farmers lack immediate access to local agricultural experts.
2. **Fragmented Market & Weather Data:** Farmers often rely on middlemen for mandi rates and generic forecasts that do not translate into actionable field advice (such as optimal spray windows based on wind speed and rain probability).
3. **Language & Accessibility Barriers:** Most agritech tools are English-only and text-heavy, excluding regional-language speakers who benefit from Hindi interfaces and voice interaction.
4. **Unreliable Rural Connectivity:** Intermittent mobile data in agricultural areas requires local caching and offline-capable workflows.

---

## 💡 Our Solution

**Khetify** consolidates daily farm decision-making into a single, mobile-first bilingual interface:

- **Kisan AI Assistant:** Context-aware agricultural Q&A powered by **UnoRouter** (with **Google Gemini** fallback) and an offline deterministic advisory fallback.
- **Live Weather & Spray Advisory:** Real-time Open-Meteo weather, air quality, 24-hour/7-day forecasts, and interactive Leaflet map location selection.
- **Live APMC Mandi Prices:** Real-time market rates fetched from India's Open Government Data (`data.gov.in`) API with bilingual crop/mandi translation and `localStorage` caching.
- **AI Crop Health Scanner:** Interactive leaf photo upload and sample leaf diagnostics (currently simulation-backed; see status table below).
- **Farm & Task Management:** Active crop tracker, Kanban-style task progress board, and farming schedule reminders persisted locally.

---

## ✅ Key Features & Implementation Status

This table reflects the **actual verified state** of each feature in the codebase:

| Feature | Web App (`web/` + `api/`) | Flutter App (`lib/`) | Implementation Details |
| :--- | :--- | :--- | :--- |
| **Kisan AI Assistant** | ✅ **Implemented** | ⚠️ **Partial / Fallback** | **Web:** Calls `POST /api/chat` → UnoRouter (`gemini-2.5-flash:free` + fallbacks) or Google Gemini (`gemini-1.5-flash` + fallbacks), with local keyword fallback (`getAIFarmingAnswer`).<br>**Flutter:** `GeminiApi` calls `gemini-pro` directly via Dio when `AppConstants.geminiApiKey` is set; otherwise uses `_getLocalFallback()`. |
| **Weather & Spray Advisory** | ✅ **Implemented** | ⚠️ **Stubbed Key / Sample** | **Web:** Live data from **Open-Meteo** Forecast, Air Quality, and Geocoding APIs, plus mock fallback.<br>**Flutter:** Targets OpenWeatherMap (`weather_api.dart`) with placeholder `YOUR_OPENWEATHER_API_KEY`; falls back to `WeatherModel.sample`. |
| **Location & Map Picker** | ✅ **Implemented** | ⚠️ **Native Only** | **Web:** Interactive **Leaflet.js** map + OpenStreetMap tiles, **Nominatim** search/reverse geocoding, browser GPS, and **ipapi.co** IP fallback.<br>**Flutter:** Uses `geolocator` on native; `main_web.dart` hardcodes Delhi coordinates (`28.6139, 77.2090`). |
| **Live APMC Mandi Prices** | ✅ **Implemented** | ❌ **Not Implemented** | **Web:** Live **data.gov.in** OGD API (`9ef84268-d588-465a-a308-a864a43d0070`), search, sort, 15-min auto-refresh, and offline `localStorage` cache. |
| **Crop Disease Scanner** | 🧪 **Simulated / Demo** | 🧪 **Simulated / Demo** | **Web:** Uploads image via `FileReader` to `localStorage` and runs `runScannerSimulation()` against static `diseaseDatabase`.<br>**Flutter:** `ScanNotifier.processImage()` waits 3 seconds and returns `ScanResultModel.lateBlight`. **No `.tflite` model file exists in `assets/models/`.** |
| **Crop Suitability Guide** | ⚠️ **Tracker Only** | 🧪 **Static Sample Data** | **Web:** Tracks user-added active crops (`state.activeCrops`).<br>**Flutter:** `CropRecommendationScreen` filters static `CropModel.samples`; `CropApi` uses placeholder `/crop-data` and `YOUR_API_KEY`. |
| **Tasks & Smart Calendar** | ✅ **Implemented (Local)** | ✅ **Implemented (Local)** | **Web:** Task board, crop stages, and schedule calendar persisted in `localStorage`.<br>**Flutter:** Persisted via `Storage` (Hive on native, `localStorage` on web). |
| **English & Hindi Localization** | ✅ **Implemented** | ⚠️ **Partial (en/hi only)** | **Web:** Complete `en`/`hi` dictionary (176+ keys), Devanagari-to-English location transliteration, and Hindi crop/mandi mapping.<br>**Flutter:** `app_en.arb` and `app_hi.arb` exist; `l10n.yaml` lists `ta`, `te`, `kn`, `ml`, but their `.arb` files do not exist. |
| **Voice Input & Text-to-Speech** | ✅ **Implemented** | ❌ **UI State Only** | **Web:** Uses browser `SpeechRecognition` (`hi-IN`/`en-US`) and `window.speechSynthesis`.<br>**Flutter:** `speech_to_text` is in `pubspec.yaml`, but `chat_screen.dart` only toggles UI flags without calling the plugin; no TTS package is configured. |
| **Offline Storage & Sync** | ⚠️ **Local Cache Only** | ⚠️ **Local + No-Op Sync** | **Web:** Persists state and Mandi cache in `localStorage`.<br>**Flutter:** Uses Hive on native (`storage_hive.dart`) and `localStorage` on Flutter Web (`storage_web.dart`). `SyncManager` queues operations, but `_executeOperation()` is a no-op stub. |

---

## 📸 Screenshots Gallery

> **Note:** No screenshot image files are currently stored in the repository. Once you capture screenshots from [https://khetify-five.vercel.app/](https://khetify-five.vercel.app/), place them in `docs/screenshots/` and link them below.

### Recommended Screenshots to Capture

| Screenshot | Recommended Filename | What to Capture |
| :--- | :--- | :--- |
| **Home Dashboard (EN/HI)** | `docs/screenshots/home-dashboard.png` | Weather banner, Mandi ticker, active crops, and daily tasks |
| **Kisan AI Assistant** | `docs/screenshots/kisan-ai-chat.png` | Live bilingual conversation with quick prompts and voice button |
| **AI Crop Health Scanner** | `docs/screenshots/crop-scanner.png` | Uploaded leaf image preview with disease diagnosis & treatment card |
| **APMC Mandi Prices** | `docs/screenshots/mandi-prices.png` | Live market prices in Hindi or English with search & sort chips |
| **Weather & Map Modal** | `docs/screenshots/weather-map.png` | 24-hour/7-day forecast and the Leaflet farm location picker |
| **Task Progress Board** | `docs/screenshots/progress-board.png` | Kanban board (`Upcoming`, `Pending`, `Done`) and schedule view |

---

## 🏗 System Architecture

```mermaid
flowchart TB
    subgraph Client["Web Client (web/index.html + web/app.js)"]
        UI["Bilingual UI (EN / HI)<br/>Leaflet Map + Speech API"]
        LS[("Browser localStorage<br/>Tasks, Crops, Scans, Cache")]
        UI <--> LS
    end

    subgraph Backend["Node.js Backend Proxy"]
        Vercel["Vercel Serverless Function<br/>(api/chat.js)"]
        Local["Local HTTP Server<br/>(server.js)"]
    end

    subgraph ExternalAPIs["External APIs"]
        Uno["UnoRouter API<br/>/v1/chat/completions"]
        Gem["Google Gemini API<br/>/v1beta/models/*"]
        Meteo["Open-Meteo APIs<br/>Weather, AQI & Geocoding"]
        Mandi["data.gov.in OGD API<br/>Live APMC Mandi Prices"]
        Osm["OpenStreetMap & Nominatim<br/>Tiles & Reverse Geocoding"]
        IpApi["ipapi.co<br/>IP Geolocation Fallback"]
    end

    UI -->|"POST /api/chat"| Vercel
    UI -->|"POST /api/chat (local)"| Local
    Vercel -->|"Primary (UNOROUTER_API_KEY)"| Uno
    Vercel -->|"Fallback (GEMINI_API_KEY)"| Gem
    Local -->|"Primary (UNOROUTER_API_KEY)"| Uno
    Local -->|"Fallback (GEMINI_API_KEY)"| Gem

    UI -->|"Direct HTTPS"| Meteo
    UI -->|"Direct HTTPS"| Mandi
    UI -->|"Direct HTTPS"| Osm
    UI -->|"Direct HTTPS"| IpApi
```

---

## 🛠 Technology Stack

### Deployed Web Application (`web/`, `api/`, `server.js`)
- **Frontend:** Vanilla HTML5, CSS3, JavaScript (ES6+), FontAwesome 6.4, Google Fonts (`Inter`, `Outfit`)
- **Maps & Location:** Leaflet.js 1.9.4, OpenStreetMap, Nominatim, `ipapi.co`
- **Weather & Market Data:** Open-Meteo Forecast/AQI/Geocoding APIs, `data.gov.in` OGD API
- **Backend & Hosting:** Node.js (`http`, `https`, `fs`, `path`), Vercel Serverless Functions (`api/chat.js`), `vercel.json`
- **AI Providers:** UnoRouter (`https://api.unorouter.com/v1/chat/completions`), Google Gemini (`generativelanguage.googleapis.com`)

### Flutter Application (`lib/`, `pubspec.yaml`, `pubspec_web.yaml`)
- **Framework:** Flutter (Dart SDK `>=3.0.0 <4.0.0`)
- **State & Routing:** `flutter_riverpod`, `go_router`
- **Networking & Connectivity:** `dio`, `connectivity_plus`
- **Storage:** `hive` & `hive_flutter` (native), `dart:js_interop` + `window.localStorage` (Flutter Web)
- **UI & Charts:** `flutter_animate`, `lottie`, `shimmer`, `fl_chart`, `google_fonts`
- **Declared Native ML/Sensors (unwired/no model asset):** `tflite_flutter`, `camera`, `image_picker`, `geolocator`, `speech_to_text`, `flutter_local_notifications`

---

## 📂 Project Folder Structure

```text
Khetify---Smarter-Farming.-Better-Harvests-master/
├── api/
│   └── chat.js                  # Vercel serverless proxy for UnoRouter & Gemini
├── web/                         # Deployed static web application
│   ├── index.html               # Single-page app layout & modals
│   ├── styles.css               # Responsive & dark-mode styling
│   ├── app.js                   # State, i18n, Mandi, Weather, Scanner, Chat, Voice
│   └── manifest.json            # Web app manifest (icons not yet added)
├── lib/                         # Flutter application source (not deployed to Vercel)
│   ├── main.dart                # Native Flutter entry point
│   ├── main_web.dart            # Flutter Web entry point (overrides weatherProvider)
│   ├── core/
│   │   ├── constants/           # AppConstants (API URLs & placeholder keys)
│   │   ├── services/            # Storage abstraction (Hive / web localStorage) & SyncManager
│   │   ├── theme/               # Colors, spacing, typography, themes
│   │   └── widgets/             # Reusable UI & connectivity widgets
│   ├── data/                    # Dio API clients, DTOs, repositories, sync models
│   ├── domain/                  # Domain models (Crop, Weather, Scan, Chat, Calendar)
│   ├── l10n/                    # app_en.arb and app_hi.arb
│   ├── presentation/            # Riverpod providers & Flutter screens
│   ├── routes/                  # go_router configuration
│   └── web/                     # Flutter Web-specific provider/repo overrides
├── assets/                      # Placeholder directories (.gitkeep only; no models/images)
├── server.js                    # Local Node.js static server + /api/chat proxy
├── vercel.json                  # Vercel config (framework: null, outputDirectory: "web")
├── .vercelignore                # Excludes lib/, assets/, pubspec*.yaml, *.bat from Vercel
├── package.json                 # Node metadata & start/dev scripts
├── pubspec.yaml                 # Native Flutter dependencies
├── pubspec_web.yaml             # Web-trimmed Flutter dependencies
├── l10n.yaml                    # Flutter localization config
├── switch_to_web.bat            # Swaps pubspec_web.yaml into pubspec.yaml
└── switch_to_native.bat         # Restores native pubspec.yaml from backup
```

---

## 🤖 AI Workflow

### 1. Deployed Web App (`/api/chat` in `api/chat.js` & `server.js`)
1. `web/app.js` (`sendChatMessage`) builds a dynamic system prompt containing the farmer's name, selected location, and active crops, plus the conversation history formatted as `{ role, parts: [{ text }] }`.
2. It sends a `POST /api/chat` request to the Node backend.
3. **Provider Selection:**
   - **UnoRouter (Primary):** If `UNOROUTER_API_KEY` is set in the environment (or the client passes an `sk-` key), the backend converts the payload to OpenAI `messages` format and calls `https://api.unorouter.com/v1/chat/completions` with sequential fallback across:
     1. `gemini-2.5-flash:free`
     2. `gemini-2.5-flash-lite:free`
     3. `gpt-4o-mini:free`
     4. `llama-3.1-8b:free`
   - **Google Gemini Direct (Fallback):** Otherwise, if `GEMINI_API_KEY` or `GOOGLE_API_KEY` is set, the backend calls `https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent` with fallback across:
     1. `gemini-1.5-flash`
     2. `gemini-2.0-flash`
     3. `gemini-1.5-pro`
4. Responses are normalized to `{ candidates: [{ content: { parts: [{ text }] } }] }`.
5. **Offline/Error Fallback:** If `/api/chat` fails or no key is configured, `web/app.js` falls back to `getAIFarmingAnswer()`, returning localized English or Hindi guidance for spraying, urea/fertilizers, and crop diseases.

### 2. Flutter App (`lib/data/api/gemini_api.dart`)
- Uses `Dio` (`ApiClient`) to call `https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent` with `AppConstants.geminiApiKey`.
- If the key is left as the placeholder `'YOUR_GEMINI_API_KEY'` or the request fails, it falls back to `_getLocalFallback()`.

---

## 💾 Offline Storage & Synchronization

### Web App (`web/app.js`)
- All user data—language (`khetify_lang`), location (`khetify_location`, `khetify_location_data`), active crops (`khetify_active_crops`), tasks (`khetify_tasks`), calendar (`khetify_calendar`), scan history (`khetify_scan_history`), chat history, and Mandi prices (`khetify_mandi_cache`)—is persisted in browser `localStorage`.
- When offline, Mandi prices load from `khetify_mandi_cache` and weather falls back to `generateMockWeather()`. When the browser fires `online`, Mandi prices refresh automatically.

### Flutter App (`lib/core/services/`)
- **Does Hive work on Flutter Web?** **No.** `lib/core/services/storage.dart` uses Dart conditional exports:
  - Native (`dart.library.io`) → `storage_hive.dart` (Hive boxes via `hive_flutter`).
  - Web (`dart.library.html`) → `storage_web.dart` (in-memory `Map` synced to `window.localStorage` via `dart:js_interop`).
  - Fallback → `storage_stub.dart`.
- **Sync Queue (`SyncManager`):** Queues `PendingOperation` items (`chatMessage`, `weatherRefresh`, `scanResult`, `calendarSync`) in `Storage` and listens to `ConnectivityService` to replay them on reconnection. Currently, `_executeOperation()` is a no-op stub (`await Future.value()`), as there is no remote backend database for user state.

---

## 🗣 Localization & Voice Capabilities

- **Web App (`web/app.js`):**
  - Supports **English (`en`)** and **Hindi (`hi`)** via `i18n` (176+ `[data-i18n]` elements), `CROP_HINDI_MAP`, `STATE_HINDI_MAP`, and `devanagariToEnglish()` for transliterating Devanagari place names back to Latin script when English is selected.
  - **Voice Input:** Uses `window.SpeechRecognition || window.webkitSpeechRecognition` (`hi-IN` or `en-US`) in `initSpeechRecognition()`.
  - **Text-to-Speech:** Uses `window.speechSynthesis` (`speakResponse()`) after stripping Markdown formatting.
- **Flutter App (`lib/l10n/`):**
  - Contains `app_en.arb` and `app_hi.arb` (143 keys). Although `l10n.yaml` lists `ta`, `te`, `kn`, and `ml`, those `.arb` files have not been created yet. Voice input and TTS are not wired in the Dart UI.

---

## 🚀 Installation & Local Setup

### Prerequisites
- **Node.js** (v18+ recommended, for the web app & `/api/chat` proxy)
- **Flutter SDK** (`>=3.0.0`, only if building the native mobile app)

### Running the Web App Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Itsme2050/Khetify.git
   cd Khetify
   ```

2. **Create `.env.local` in the project root:**
   ```env
   UNOROUTER_API_KEY=your_unorouter_api_key_here
   # Or use a direct Google Gemini key instead:
   # GEMINI_API_KEY=your_gemini_api_key_here
   ```

3. **Start the Node.js server:**
   ```bash
   npm start
   ```
   The server starts on `http://localhost:3000` (or `PORT` env var) and automatically opens your default browser.

### Running the Flutter Mobile App (Optional)

```bash
flutter pub get
flutter gen-l10n
flutter run
```

> To build Flutter for web using `pubspec_web.yaml`, run `switch_to_web.bat`, then `flutter pub get` and `flutter build web -t lib/main_web.dart`, and restore with `switch_to_native.bat`.

---

## 🔑 Environment Variables & API Configuration

| Variable / Key | Where Used | Required? | Purpose |
| :--- | :--- | :--- | :--- |
| `UNOROUTER_API_KEY` | `api/chat.js`, `server.js` | Recommended | Authenticates `POST /api/chat` with UnoRouter (`sk-...`). |
| `GEMINI_API_KEY` / `GOOGLE_API_KEY` | `api/chat.js`, `server.js` | Optional fallback | Direct Google Gemini API key if not using UnoRouter. |
| `PORT` | `server.js` | Optional | Local server port (defaults to `3000`). |
| `AppConstants.weatherApiKey` | `lib/core/constants/app_constants.dart` | Flutter only | OpenWeatherMap API key (placeholder by default). |
| `AppConstants.geminiApiKey` | `lib/core/constants/app_constants.dart` | Flutter only | Direct Gemini key for Flutter app (placeholder by default). |

---

## ☁️ Deployment Instructions (Vercel)

This repository is pre-configured for Vercel via `vercel.json` and `.vercelignore`:

1. Import **`Itsme2050/Khetify`** at [vercel.com/new](https://vercel.com/new).
2. Ensure **Framework Preset** is set to **Other** (`vercel.json` sets `"framework": null` and `"outputDirectory": "web"`).
3. Under **Environment Variables**, add:
   - `UNOROUTER_API_KEY` = `your_unorouter_api_key` *(or `GEMINI_API_KEY`)*
4. Click **Deploy**. Vercel serves `web/` as static assets and routes `POST /api/chat` to `api/chat.js`.

---

## 🧪 Testing Instructions

No automated unit or integration test suite is currently included in `package.json` or `test/`. You can verify the project manually:

1. **Syntax Checks:**
   ```bash
   node --check server.js
   node --check api/chat.js
   node --check web/app.js
   ```
2. **Verify `/api/chat` Endpoint Locally:**
   ```bash
   curl -X POST http://localhost:3000/api/chat \
     -H "Content-Type: application/json" \
     -d '{"systemInstruction":"You are Khetify Kisan AI.","contents":[{"role":"user","parts":[{"text":"Is today good for wheat spraying?"}]}]}'
   ```
3. **Manual UI Verification:**
   - Toggle **English ↔ हिन्दी** and verify home, weather, and mandi cards translate cleanly.
   - Open **Change Farm Location** → test **Use My Current Location** and map pin drag.
   - Open **Scan** → test sample leaf chips and photo upload.
   - Open **Kisan AI** → send a message and test voice input/TTS in a Chromium browser.

---

## 🔒 Security & Privacy Considerations

Verified findings from inspecting `server.js`, `api/chat.js`, and `web/app.js`:

1. **Client-Side Mandi API Key:** `MANDI_API_KEY` (`data.gov.in`) is embedded directly in `web/app.js`. Moving Mandi requests to a `/api/mandi` serverless proxy is recommended for production.
2. **Client-Supplied AI Key Override:** `/api/chat` accepts an optional `payload.apiKey` from the browser's `localStorage` modal (`🔑` icon). While convenient for bring-your-own-key testing, server environment keys (`UNOROUTER_API_KEY` / `GEMINI_API_KEY`) take precedence.
3. **`server.js` Local Hardening:**
   - `server.js` uses `child_process.exec` to open `http://localhost:${PORT}` on startup. Avoid passing untrusted `PORT` values.
   - `server.js` checks `filePath.startsWith(WEB_DIR)` for path traversal; using `path.resolve` with `WEB_DIR + path.sep` and adding a request body size limit on `/api/chat` is recommended for stricter hardening.
4. **No Server-Side User Database:** All user data (farm size, crops, tasks, scan images, chat history) remains in the user's browser `localStorage` (or local Hive on native Flutter).

---

## ⚠️ Current Limitations & Future Roadmap

### Current Limitations
- **Simulated Crop Disease Scanner:** Neither the web app nor the Flutter app runs a real computer vision / TFLite model yet (`assets/models/` is empty).
- **No Cloud User Sync:** `SyncManager` in Flutter is a local stub without a remote database backend.
- **Missing PWA Icons:** `web/manifest.json` references `icons/Icon-192.png` and `icons/Icon-512.png`, which are not present in `web/`.
- **Incomplete Multi-Language ARB Files:** Only English and Hindi `.arb` files exist in `lib/l10n/`.

### Future Roadmap
- [ ] Train and integrate a real crop disease classification model (vision API in `/api/scan` for web and `.tflite` in `assets/models/` for Flutter).
- [ ] Proxy `data.gov.in` Mandi requests through `/api/mandi` to keep API keys server-side.
- [ ] Add PWA icons referenced by `web/manifest.json` and a Service Worker for full offline PWA support.
- [ ] Add `.arb` translations for `ta`, `te`, `kn`, and `ml` declared in `l10n.yaml`.
- [ ] Add automated unit and end-to-end tests.

---

## 🤝 Contributing

Contributions are welcome! To contribute:

1. Fork the repository (`https://github.com/Itsme2050/Khetify`).
2. Create a feature branch (`git checkout -b feature/your-feature`).
3. Commit your changes with clear messages and run `node --check` on modified JS files.
4. Open a Pull Request describing what was changed and tested.

---

## 📄 License

`package.json` specifies `"license": "MIT"` (Author: Antigravity Team). Note that no standalone `LICENSE` file is currently present in the repository root.
