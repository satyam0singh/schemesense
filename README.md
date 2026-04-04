# 🚀 SchemeAssist AI: Smart Government & Startup Hub

**Empowering Indians through AI-Driven Discovery, Seamless Analytics, and Location-Aware Support.**

SchemeAssist AI is a premium, AI-native Flutter application designed for a modern India. It transforms the complex landscape of government schemes and startup grants into a personalized, intuitive, and high-fidelity experience using state-of-the-art AI extraction and mapping technologies.

---

## ✨ Key Specs & Core Features

### 🤖 Intelligent AI Assistant (v2)
- **Personalized Context**: Automatically passes user profile data (Age, Income, Occupation, State) to the AI for tailored eligibility advice.
- **Interactive Discovery**: Features **Smart Suggestion Chips** that allow users to explore related schemes with a single tap.
- **Accessibility**: Integrated **Text-to-Speech (TTS)** for bilingual (English/Hindi) support.

### 📑 AI PDF Analytics (PDF-to-Data)
- **Instant Extraction**: Upload any government scheme PDF directly to the app.
- **Structured Data**: Our AI instantly parses unregulated documents into structured sections: Benefits, Eligibility, Required Documents, and Official Links.
- **Robust Parsing**: Advanced field-mapping that handles various document formats and jargon.

### 📍 Nearby Help Centers (Google Maps)
- **Real-Time GPS**: Uses the device's location to find the nearest BDO/CSC assistance centers.
- **Interactive Mapping**: Powered by **Google Maps SDK** with custom markers and office information cards.
- **Direct Navigation**: Integrated with Google Maps for one-tap directions to any service center.

### 🚀 Startup Discovery Mode
- **Ecosystem Explorer**: A dedicated navigation tab specifically for entrepreneurs with a "Discovery-over-Exclusion" philosophy.
- **Innovation Branding**: Uses a premium **Indigo (#6366F1)** theme to distinguish innovation grants.
- **Real-Time API Sync**: Integrated with the `/startups` endpoint for the latest seed funds and incubation programs.

### 🛡️ Blockchain Document Verification (Algorand)
- **Immutable Notarization**: Securely store document hashes on the Algorand blockchain to prevent data tampering.
- **Integrity Checking**: Real-time verification of uploaded files against blockchain records with cryptographic certainty.
- **Trust Layer**: Integrated "Blockchain Secure" badge and detailed transaction history for every notarized document.

---

## 🛠️ Tech Stack & Architecture

- **Frontend**: Flutter (3.10.0+) / Material 3 Design
- **Mapping**: Google Maps SDK for Flutter
- **Location**: Geolocator (GPS Services)
- **Backend API**: FastAPI (Python) on Render / Algorand SDK
- **AI Engine**: Gemini Pro / LangGraph (context-aware logic)

### 📂 Entire Project Structure (`lib/`)

```text
lib/
├── main.dart                       # App entry point & theme configuration
├── constants/
│   └── app_constants.dart          # Design system, high-fidelity colors, & spacing
├── models/
│   ├── scheme_model.dart           # AI-aware data modeling with multi-key fallbacks
│   ├── office_model.dart           # Mapping-enabled government office model
│   ├── chat_message_model.dart     # Metadata-enabled chat message structure
│   └── transaction_model.dart      # (Internal) Tracking for app interactions
├── services/
│   ├── api_service.dart            # Core networking (Schemes, Startups, Upload, Mapping)
│   ├── chat_service.dart           # Context-aware AI conversation handler
│   ├── blockchain_service.dart     # Algorand blockchain integration (Notarization/Verification)
│   └── http_service.dart           # Base HTTP client with timeout & error handling
├── screens/
│   ├── main_navigation_screen.dart # 4-tab Hub (Discover, My Schemes, Startups, Upload)
│   ├── dashboard_screen.dart       # Main entry point with interactive Simulator
│   ├── home_screen.dart            # Multi-step eligibility profiling form
│   ├── loading_screen.dart         # AI processing with dynamic animations
│   ├── schemes_result_screen.dart  # Semantic search results & result filtering
│   ├── details_screen.dart         # High-fidelity scheme overview with Mapping/AI
│   ├── startup_discovery_screen.dart # Specialized Innovation Hub
│   ├── chat_screen.dart            # Interactive AI Assistant with Suggestion Chips
│   ├── upload_scheme_screen.dart   # Premium PDF-to-Data upload interface
│   ├── blockchain_verification_screen.dart # Blockchain notarization & integrity UI
│   ├── nearby_offices_screen.dart  # Interactive Google Maps help center explorer
│   ├── apply_screen.dart           # Secure multi-step document submission
│   └── landing_screen.dart         # Onboarding and brand positioning
└── widgets/
    ├── scheme_card.dart            # Context-aware branding (Full/Partial/Ecosystem)
    ├── chat_bubble.dart            # Interactive AI responses with TTS support
    ├── balance_card.dart           # (Internal) Profile summary card
    └── transaction_tile.dart       # (Internal) Interaction history tracking
```

---

## 🧪 API Endpoints Consumed

| Endpoint | Method | Purpose |
| :--- | :--- | :--- |
| `/get-schemes` | `POST` | Matches user profile to general government schemes. |
| `/startups` | `GET` | Fetches innovation grants and ecosystem opportunities. |
| `/upload-scheme-pdf` | `POST` | AI-driven extraction of structured data from PDFs. |
| `/nearest-offices` | `GET` | Finds nearby help centers based on lat/lng coordinates. |
| `/chat` | `POST` | Context-aware AI conversation with profile matching. |
| `/blockchain/store-hash` | `POST` | Notarizes a document hash on the Algorand blockchain. |
| `/blockchain/verify-doc` | `POST` | Verifies document integrity against stored blockchain records. |

---

## 🚀 Setup & Installation

1. **Clone & Install**
   ```bash
   git clone <repository_url>
   flutter pub get
   ```

2. **Configure Google Maps**
   - **Android**: Add your API key to `android/app/src/main/AndroidManifest.xml`.
   - **iOS**: Add your API key to `ios/Runner/AppDelegate.swift`.

3. **Run Application**
   ```bash
   flutter run
   ```

---

## 📦 Core Dependencies
- `http: ^1.1.0` - Networking
- `google_maps_flutter: ^2.5.3` - Mapping
- `geolocator: ^14.0.2` - GPS/Location
- `file_picker: ^10.3.10` - PDF Uploads
- `flutter_tts: ^4.2.5` - AI Voice Synthesis
- `url_launcher: ^6.3.2` - Navigation & External Links

---

## 🏛️ License & Credits
Copyright © 2026 **SchemeAssist AI Team**. Designed for a Digitally Empowered India. 🇮🇳🚀
