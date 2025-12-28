# Lost and Found

A full-stack Lost and Found application built with [Serverpod](https://serverpod.dev/) (Dart backend) and Flutter (frontend), featuring AI-powered image analysis and semantic matching using Google's Gemini API.

## Features

- 🔍 **AI Vision Analysis**: Automatically analyze uploaded images to extract item details
- 🤖 **Semantic Matching**: Find similar items using AI-powered embeddings
- 📸 **Multi-photo Upload**: Support for multiple photos per item
- 🔐 **Email Authentication**: Secure user authentication with email/password
- 📱 **Responsive Design**: Works on web, mobile, and desktop

## Prerequisites

Before you begin, ensure you have the following installed:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.0 or higher)
- [Dart SDK](https://dart.dev/get-dart) (3.0 or higher)
- [Docker Desktop](https://www.docker.com/products/docker-desktop) (for PostgreSQL and Redis)
- Serverpod CLI:
  ```bash
  dart pub global activate serverpod_cli
  ```

## Quick Start

### 1. Clone and Setup

```bash
git clone <your-repo-url>
cd lost_and_found
```

### 2. Start Docker Services

Start PostgreSQL and Redis containers:

```bash
cd lost_and_found_server
docker compose up --build --detach
```

This will start:
- PostgreSQL with pgvector extension (port 8090)
- Redis (port 8091)
- Test databases for both services

### 3. Configure Secrets

Create or update `lost_and_found_server/config/passwords.yaml` with your credentials:

```yaml
development:
  database: 'Tf4cbVx9CDeP49cSkZBwLo_TmoT4TSTg'  # From docker-compose.yaml
  redis: 'PaxSeWFpR9Dr091WeW9Uihj7a_a0_76m'      # From docker-compose.yaml
  geminiApiKey: 'YOUR_GEMINI_API_KEY_HERE'       # Get from Google AI Studio
  
  # Authentication secrets (generate secure random strings for production)
  jwtRefreshTokenHashPepper: 'dev_pepper_change_in_production'
  jwtHmacSha512PrivateKey: 'dev_secret_key_change_in_production'
  serviceSecret: 'dev_service_secret_change_in_production'
  emailSecretHashPepper: 'dev_email_pepper_change_in_production'
```

> **Note**: Get your Gemini API key from [Google AI Studio](https://makersuite.google.com/app/apikey)

### 4. Generate Serverpod Code

Generate the protocol and client code:

```bash
cd lost_and_found_server
serverpod generate
```

This creates:
- Server-side protocol classes
- Client-side protocol classes (in `lost_and_found_client/`)
- Database models

### 5. Apply Database Migrations

Run migrations to set up the database schema:

```bash
dart run bin/main.dart --apply-migrations
```

### 6. Start the Server

```bash
dart run bin/main.dart
```

The server will start on:
- API Server: `http://localhost:8080`
- Web Server: `http://localhost:8082`
- Insights Server: `http://localhost:8081`

### 7. Run the Flutter App

In a new terminal:

```bash
cd lost_and_found_flutter
flutter run -d chrome
```

Or for other platforms:
```bash
flutter run -d macos    # macOS
flutter run -d windows  # Windows
flutter run -d linux    # Linux
```

## Testing the AI Agents

### Test Vision Agent

```bash
curl -X POST http://localhost:8080/items/testVisionAgent \
  -H "Content-Type: application/json" \
  -d '{}'
```

Expected response:
```
✅ SUCCESS! Vision Agent is working!
API Key: Valid
Embedding size: 768 dimensions
Gemini API: Connected
```

### Test Matching Agent

```bash
curl -X POST http://localhost:8080/items/testMatchingAgent \
  -H "Content-Type: application/json" \
  -d '{"query": "black Nike backpack"}'
```

Expected response:
```
Matching Agent Test: Found X items for "black Nike backpack"
```

## Development Workflow

### Modifying Protocol Files

If you modify any `.yaml` files in `lost_and_found_server/lib/src/protocol/`:

1. Regenerate code:
   ```bash
   cd lost_and_found_server
   serverpod generate
   ```

2. Restart the server:
   ```bash
   dart run bin/main.dart
   ```

3. Hot reload the Flutter app (press `r` in the Flutter terminal)

### Database Migrations

After modifying protocol files that affect the database:

1. Create a migration:
   ```bash
   serverpod create-migration
   ```

2. Apply the migration:
   ```bash
   dart run bin/main.dart --apply-migrations
   ```

### Building for Production

#### Build Flutter Web App

```bash
cd lost_and_found_flutter
flutter build web --base-href /app/ --wasm -o ../lost_and_found_server/web/app
```

This builds the Flutter app and places it in the server's web directory, making it accessible at `http://localhost:8082/app/`

#### Build Server for Production

```bash
cd lost_and_found_server
dart compile exe bin/main.dart -o lost_and_found_server
```

## Project Structure

```
lost_and_found/
├── lost_and_found_server/          # Serverpod backend
│   ├── lib/
│   │   ├── src/
│   │   │   ├── endpoints/          # API endpoints
│   │   │   ├── protocol/           # Data models (YAML)
│   │   │   └── services/           # Business logic
│   │   │       └── agents/         # AI agents
│   │   └── server.dart             # Server entry point
│   ├── config/                     # Configuration files
│   │   ├── development.yaml
│   │   └── passwords.yaml          # Secrets (gitignored)
│   └── docker-compose.yaml         # Docker services
│
├── lost_and_found_flutter/         # Flutter frontend
│   ├── lib/
│   │   ├── screens/                # UI screens
│   │   ├── widgets/                # Reusable widgets
│   │   └── services/               # API service layer
│   └── pubspec.yaml
│
└── lost_and_found_client/          # Generated client library
    └── lib/
        └── src/protocol/           # Generated from server
```

## Key Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/items/uploadItemWithVision` | POST | Upload item with AI analysis |
| `/items/testVisionAgent` | POST | Test Vision Agent |
| `/items/testMatchingAgent` | POST | Test Matching Agent |
| `/items/search` | POST | Search items |
| `/items/reportLost` | POST | Report lost item |
| `/items/reportFound` | POST | Report found item |

## Troubleshooting

### Server won't start

1. **Check Docker services**:
   ```bash
   docker compose ps
   ```
   All services should show "Up"

2. **Check database connection**:
   - Verify `config/development.yaml` has correct host/port
   - Default: `localhost:8090` for PostgreSQL

3. **Check passwords.yaml**:
   - Ensure all required secrets are present
   - Gemini API key is valid

### Flutter app won't compile

1. **Regenerate Serverpod code**:
   ```bash
   cd lost_and_found_server
   serverpod generate
   ```

2. **Clean Flutter build**:
   ```bash
   cd lost_and_found_flutter
   flutter clean
   flutter pub get
   ```

### Vision Agent fails

1. **Verify Gemini API key**:
   - Check `config/passwords.yaml`
   - Test key at [Google AI Studio](https://makersuite.google.com/)

2. **Check API quota**:
   - Gemini API has rate limits
   - Check your quota in Google Cloud Console

### Database migration errors

1. **Reset database** (development only):
   ```bash
   docker compose down -v
   docker compose up --build --detach
   dart run bin/main.dart --apply-migrations
   ```

## Environment Variables

Alternative to `passwords.yaml`, you can use environment variables:

```bash
export SERVERPOD_PASSWORD_database="your_db_password"
export SERVERPOD_PASSWORD_redis="your_redis_password"
export SERVERPOD_PASSWORD_geminiApiKey="your_gemini_key"
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `dart test`
5. Submit a pull request

## License

[Your License Here]

## Support

For issues and questions:
- Open an issue on GitHub
- Check [Serverpod documentation](https://docs.serverpod.dev/)
- Check [Flutter documentation](https://docs.flutter.dev/)
