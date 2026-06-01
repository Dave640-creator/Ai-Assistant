# 🤖 AI Coding Assistant

A Flutter Android app na coding assistant powered by **Gemini 2.0 Flash API** (FREE!).

## Features
- 💬 Chat interface para sa coding questions
- 📝 Markdown rendering with syntax highlighting
- 📋 Copy code button
- 🗑️ Clear chat
- 💾 API key stored locally (secure)
- ⌨️ Typing indicator animation

## Setup

### Step 1: Kumuha ng FREE Gemini API Key
1. Pumunta sa https://aistudio.google.com
2. Sign in gamit ang Google account
3. Click "Get API Key" → "Create API Key"
4. I-copy ang key

### Step 2: I-install ang dependencies
```bash
flutter pub get
```

### Step 3: I-run ang app
```bash
flutter run
```

### Step 4: I-add ang API Key sa app
1. I-open ang app
2. Click Settings (⚙️) sa top right
3. I-paste ang Gemini API key
4. Click "Save API Key"

## Project Structure
```
lib/
├── main.dart              # App entry point
├── models/
│   └── message.dart       # Message model
├── screens/
│   ├── chat_screen.dart   # Main chat UI
│   └── settings_screen.dart # API key settings
├── services/
│   └── gemini_service.dart # Gemini API calls
└── widgets/
    ├── message_bubble.dart  # Chat bubbles
    └── typing_indicator.dart # Loading animation
```

## Cost
- **FREE** gamit ang Gemini 2.0 Flash
- 1,500 requests per day — libre!
- Walang credit card needed

## Tech Stack
- Flutter 3.x
- Gemini 2.0 Flash API
- flutter_markdown
- shared_preferences
- http
