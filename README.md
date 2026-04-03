# 🚀 SchemeAssist AI: Smart Government & Startup Hub

**Empowering Indians through AI-Driven Discovery and Frictionless Application.**

SchemeAssist AI is a premium Flutter application designed for a modern India. It transforms the complex landscape of government schemes and startup grants into a personalized, intuitive, and high-fidelity experience.

---

## ✨ Exact Specifications & Core Features

### 🤖 Intelligent AI Assistant (v2)
- **Personalized Context**: Sends user demographic data (Age, Income, Occupation, State) to the backend for tailored eligibility advice.
- **Interactive Discovery**: Includes **Smart Suggestion Chips** that allow users to explore related schemes with a single tap.
- **Multi-Modal Support**: Integrated **Text-to-Speech (TTS)** for accessibility and bilingual support (English/Hindi auto-detection).
- **Direct Link Actions**: AI can suggest and provide direct links to official portals or in-app apply screens.

### 🚀 Startup Discovery Mode
- **Unfiltered Ecosystem Explorer**: A dedicated navigation tab specifically for entrepreneurs that follows a "Discovery-over-Exclusion" philosophy.
- **Innovation Branding**: Uses a premium **Indigo (Indigo #6366F1)** theme to distinguish startup grants from standard benefits.
- **Real-Time API Sync**: Directly integrated with the `/startups` endpoint to showcase the latest seed funds, loans, and incubation programs regardless of initial profile matching.
- **Ecosystem Match Status**: Clearly labels non-matching schemes as "Ecosystem Opportunities" to encourage exploration.

### 📑 In-App Quick Apply Flow
- **Seamless Forms**: Multi-step, secure application process within the app itself.
- **Document Manager**: Integrated `file_picker` support for uploading Aadhaar, PAN, and Pitch Decks directly to the digital vault.
- **Transparency**: Dual-action paths allowing users to choose between the **In-App Guided Flow** or the **Official Government Portal**.

### 🎯 Semantic Matching Engine
- **Confidence Scoring**: Advanced backend-driven eligibility engine with percentage-based confidence scores.
- **Match Reasoning**: Explains *why* a user was matched (or partially matched) to a specific scheme in simple, jargon-free language.

---

## 🛠️ Tech Stack & Architecture

- **Frontend**: Flutter (3.0.0+) with Material 3 design system.
- **Backend API**: FastAPI (Python) hosted on Render.
- **AI Engine**: Gemini Pro via LangGraph (supports context-aware conversation).
- **Aesthetics**: Custom Teal (`#0D9488`) and Navy (`#1E293B`) palette with modern glassmorphism and micro-animations.

### Project Architecture (`lib/`)
```text
lib/
├── constants/
│   └── app_constants.dart          # Design system tokens & Indigo innovation theme
├── models/
│   ├── scheme_model.dart           # Discovery-aware data modeling
│   └── chat_message_model.dart     # Metadata-enabled chat messages
├── services/
│   ├── api_service.dart            # Core networking for /schemes and /startups
│   └── chat_service.dart           # Personalized AI Chat backend communication
├── screens/
│   ├── main_navigation_screen.dart # 4-tab bottom nav with integrated Discovery Mode
│   ├── startup_discovery_screen.dart # Dedicated Innovation Explorer
│   ├── apply_screen.dart           # Secure multi-step document submission
│   ├── chat_screen.dart            # Interactive AI Assistant with suggestion chips
│   ├── schemes_result_screen.dart  # Semantic search and result list
│   └── details_screen.dart         # High-fidelity scheme overview
└── widgets/
    ├── scheme_card.dart            # Context-aware branding (Full/Partial/Ecosystem)
    └── chat_bubble.dart            # Interactive AI responses with TTS/Chips
```

---

## 🧪 API Endpoints Consumed

| Endpoint | Method | Purpose |
| :--- | :--- | :--- |
| `/get-schemes` | `POST` | Matches user profile to general government schemes. |
| `/startups` | `GET` | Fetches unfiltered innovation grants and ecosystem opportunities. |
| `/chat` | `POST` | Personalized conversation with scheme/profile context. |

---

## 🚀 Setup & Installation

1. **Clone & Install**
   ```bash
   git clone <repository_url>
   flutter pub get
   ```

2. **Configure Backend**
   API is pre-configured to point to: `https://schemesense-backened.onrender.com`

3. **Run for Performance**
   ```bash
   flutter run --release
   ```

---

## 📦 Core Dependencies
- `http: ^1.1.0` - API communication.
- `url_launcher: ^6.3.2` - External portal access.
- `flutter_tts: ^4.2.5` - AI voice synthesis.
- `file_picker: ^10.3.10` - Document submission.

---

## 🏛️ License & Credits
Copyright © 2026 **SchemeAssist AI Team**. Designed for a Digitally Empowered India. 🇮🇳🚀
