# 🚀 Lost & Found - 2 Minute Setup

## 1. Prerequisites
Ensure you have **Docker**, **Flutter**, and **Dart** installed.
Install Serverpod CLI: `dart pub global activate serverpod_cli`

## 2. Start Database (Terminal 1)
```bash
cd lost_and_found_server
# Update config/passwords.yaml with your Gemini API Key if needed
docker compose up -d
```

## 3. Setup Server (Terminal 1)
```bash
# Generate code
serverpod generate

# Initialize database
dart run bin/main.dart --apply-migrations

# Start Server
dart run bin/main.dart
```
*(Keep this terminal open)*

## 4. Start App (Terminal 2)
```bash
cd lost_and_found_flutter
flutter run -d chrome
```

**That's it!** The app will open in Chrome.
