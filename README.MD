# AgentGuard — AI-Powered Lost & Found Platform

> **The future of lost & found. Powered by Google Gemini AI.**

[![Flutter](https://img.shields.io/badge/Flutter-3.32+-02569B?style=flat&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.8+-0175C2?style=flat&logo=dart&logoColor=white)](https://dart.dev)
[![Serverpod](https://img.shields.io/badge/Serverpod-3.1-7C3AED?style=flat)](https://serverpod.dev)
[![Gemini AI](https://img.shields.io/badge/Gemini-2.0%20Flash-4285F4?style=flat&logo=google&logoColor=white)](https://ai.google.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-pgvector-336791?style=flat&logo=postgresql&logoColor=white)](https://github.com/pgvector/pgvector)
[![License](https://img.shields.io/badge/License-MIT-22c55e?style=flat)](LICENSE)

AgentGuard is a full-stack, production-ready **Lost & Found** application built with **Flutter** and **Serverpod**. It runs a **multi-agent AI pipeline** powered by Google Gemini to automatically analyze item photos, match lost items with found ones using semantic vector search, and verify ownership through AI-driven interrogation — without any manual staff intervention.

---

## Table of Contents

- [Features](#features)
- [AI Agent Pipeline](#ai-agent-pipeline)
- [Application Screens](#application-screens)
- [Architecture](#architecture)
- [Data Models](#data-models)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
- [Development Guide](#development-guide)
- [Project Structure](#project-structure)
- [Environment Configuration](#environment-configuration)
- [Deployment](#deployment)
- [Contributing](#contributing)

---

## Features

### Core Functionality

- **Report Lost Items** — Submit a text description with optional photos; AI auto-generates a searchable, structured item profile.
- **Report Found Items** — Upload or take photos; Gemini Vision AI instantly extracts brand, color, material, unique features, and damage marks.
- **AI-Powered Matching** — Semantic vector search (768-dimensional embeddings via `text-embedding-004`) surfaces the best matches automatically.
- **Managed Claim System** — Users submit claims with proof photos; AI compares photos and auto-approves, auto-rejects, or flags for manual review.
- **Ownership Interrogation** — When photo comparison is inconclusive, an AI agent generates 5 targeted questions (easy → medium → hard) that only the true owner would know.
- **Real-Time Chat** — Built-in messaging for approved claimants and item finders to coordinate pickup.
- **In-App Notifications** — Instant alerts for new claims, claim decisions, messages, and matches.
- **User Profiles & Karma** — Each user has a profile with city/state/country (via Google Places Autocomplete) and a karma score based on items found and returned.

### Authentication & Security

- **Serverpod IDP Authentication** — Secure email/password sign-in via Serverpod's built-in identity provider.
- **Profile Completion Flow** — New users are guided through a name + address setup step (Google Places autocomplete) before accessing the dashboard.
- **LLM Guard** — Every claim description is screened by `gemini-1.5-flash` for inappropriate content and spam before processing.
- **Authorization Enforcement** — All sensitive endpoints verify that only item owners can approve/reject claims, update item status, or delete items.

### UI / UX

- **Animated Landing Page** — 4 full-screen sections with a particle network background, glassmorphism feature cards, and scroll-synced navigation dots.
- **Frosted Glass Sign-In** — Blurred backdrop login card with animated logo glow and entry animations.
- **Responsive Design** — Mobile-first layout with adaptive grid counts and responsive padding.
- **Google Fonts** — Poppins, Montserrat, and Inter typography.
- **Flutter Animate** — Micro-animations on all key UI elements (fade-in, slide, scale, pulse).

---

## AI Agent Pipeline

AgentGuard runs a **4-stage multi-agent AI pipeline** on every item upload and claim.

```
Photo Upload
    |
    v
[Agent 1: Vision Agent]       gemini-2.0-flash-exp
    Analyzes photos
    Extracts: type, brand, color, material,
              unique features, damage marks, serial numbers
    Generates 768-dim text embedding for semantic search
    |
    v
[Agent 2: Matching Agent]     Cosine Similarity (pgvector)
    Compares query embedding vs all active items in DB
    Returns top matches with confidence score (>=50%)
    Searches opposite type (lost <-> found)
    |
    v  (when a claim is submitted)
[LLM Guard - Safety Layer]    gemini-1.5-flash
    Screens claim description for inappropriate content
    Validates claim legitimacy
    Flags low-confidence or suspicious claims
    |
    v
[Agent 3: Validation Agent]   gemini-2.0-flash-exp
    Compares found-item photos vs claim proof photos
    Checks: brand, color, unique features, damage marks
    >=90% confidence  -> AUTO-APPROVE
    70-89% confidence -> Manual review
    <70% confidence   -> AUTO-DENY
    |
    v  (if inconclusive)
[Agent 4: Interrogation Agent] gemini-2.0-flash-exp
    Generates 5 ownership verification questions
    Difficulty: easy -> medium -> hard
    Evaluates answers for accuracy, specificity, consistency
    Score >=80 (VERIFIED)  -> Claim approved
    Score <40  (SUSPICIOUS) -> Claim rejected
```

### Agent Summary

| Agent | Model | Purpose |
|---|---|---|
| Vision Agent | `gemini-2.0-flash-exp` | Extracts structured item details from photos; generates 768-dim embeddings via `text-embedding-004` |
| Matching Agent | Cosine Similarity | Vector similarity search against all active items stored with pgvector |
| LLM Guard | `gemini-1.5-flash` | Safety and content screening layer for all user-submitted text |
| Validation Agent | `gemini-2.0-flash-exp` | Photo-to-photo comparison for AI-based claim verification |
| Interrogation Agent | `gemini-2.0-flash-exp` | Conversational ownership verification when photos are inconclusive |

---

## Application Screens

### Public (Unauthenticated)

| Screen | File | Description |
|---|---|---|
| Landing Page | `interactive_landing_page.dart` | 4-section scrollable page with particle background, glassmorphism feature cards (AI Vision, Smart Alerts, Secure Return), section progress dots |
| Sign In | `sign_in_screen.dart` | Frosted-glass login card with Serverpod IDP widget, animated logo, and profile completion wizard with Google Places address autocomplete |
| Features | `features_page.dart` | Detailed feature showcase |
| How It Works | `how_it_works_page.dart` | Step-by-step guide |
| About | `about_page.dart` | About the project |

### Authenticated App

| Screen | File | Description |
|---|---|---|
| Dashboard | `app_dashboard_page.dart` | Main hub showing active lost & found items with category filters, search, and quick-report buttons |
| Report Lost Item | `report_lost_item_page.dart` | Form to report a lost item with description, category, location, and date |
| Report Found Item | `report_found_item_page.dart` | Form to report a found item; triggers full AI Vision analysis pipeline on upload |
| Item Detail | `item_detail_page.dart` | Full item view with AI analysis breakdown, report details, photo gallery, and action buttons |
| Item Detail by ID | `item_detail_by_id_page.dart` | Deep-link capable item detail screen by numeric ID |
| Matching Results | `matching_results_page.dart` | Shows AI-found potential matches with similarity scores after an item is reported |
| Item Comparison | `item_comparison_page.dart` | Side-by-side AI comparison view for a lost item and a potential match |
| Search Lost Items | `search_lost_items_page.dart` | Semantic search powered by the Matching Agent with category and location filters |
| Claim Item | `claim_item_page.dart` | Claim submission form with proof photo upload and ownership description |
| Claim Result | `claim_result_page.dart` | Displays AI validation result (approved / pending / rejected) with confidence score |
| My Reports | `my_reports_page.dart` | User's own lost/found reports with edit and delete controls |
| My Claims | `my_claims_page.dart` | Claims the user has submitted; shows validation score and proof photos |
| Chat | `chat_page.dart` | Direct messaging between item owner and approved claimant, with read receipts |
| My Conversations | `my_conversations_page.dart` | Inbox listing all active conversations grouped by item |
| Notifications | `notifications_page.dart` | Real-time notification feed (claims, approvals, messages, matches) |
| Profile | `profile_page.dart` | User profile with stats (items lost, found, karma), personal info, and edit functionality |
| Vision Test | `vision_test_page.dart` | Developer tool to test the Vision Agent directly with a photo |

---

## Architecture

```
lost_and_found/
├── lost_and_found_flutter/      # Flutter frontend (Web / iOS / Android / macOS)
│   └── lib/
│       ├── screens/             # 21 full application screens
│       ├── widgets/             # Reusable UI components
│       ├── services/            # API client & Google Places service
│       └── config/              # Theme, routing (go_router)
│
├── lost_and_found_server/       # Dart/Serverpod backend
│   ├── lib/src/
│   │   ├── endpoints/           # 7 REST-style API endpoints
│   │   ├── services/
│   │   │   ├── agents/          # 5 AI agent implementations
│   │   │   ├── email_service.dart
│   │   │   └── photo_storage_service.dart
│   │   ├── protocol/            # 13 Serverpod data model YAML files
│   │   └── web/                 # Serverpod web dashboard
│   ├── migrations/              # PostgreSQL migration files
│   ├── docker-compose.yaml      # PostgreSQL (pgvector) + Redis
│   └── Dockerfile               # Production container
│
└── lost_and_found_client/       # Auto-generated Dart client library
```

### Backend Endpoints

| Endpoint | Key Methods | Description |
|---|---|---|
| `ItemsEndpoint` | `reportLost`, `reportFound`, `search`, `searchWithMatching`, `uploadItemWithVision`, `getMatchingSuggestions`, `updateItem`, `deleteItem` | Full item lifecycle + AI vision upload + semantic search |
| `ClaimsEndpoint` | `createClaim`, `getClaimsForItem`, `updateClaimStatus`, `getMyClaims`, `getVerificationQuestions`, `submitVerificationAnswers` | Claim lifecycle + AI validation + interrogation |
| `ChatEndpoint` | `sendMessage`, `getConversation`, `getMyConversations`, `markMessagesAsRead` | Real-time messaging between users |
| `NotificationsEndpoint` | `getMyNotifications`, `markAsRead` | Push notification management |
| `UserProfileEndpoint` | `getMyProfile`, `upsertMyProfile` | Profile CRUD |
| `UserStatsEndpoint` | `getMyStats` | Karma, found count, lost count |
| `GooglePlacesEndpoint` | `searchPredictions`, `getDetails` | Server-proxied Google Places API |

---

## Data Models

Defined as Serverpod YAML protocol files and auto-generated to Dart classes and PostgreSQL migrations.

| Model | Key Fields |
|---|---|
| `Item` | `type` (lost/found), `title`, `description`, `category`, `location`, `status`, `imageUrls`, `aiAnalysis` (JSON), `embedding` (768-dim float list), `matchScore`, `reporterId` |
| `Claim` | `itemId`, `claimerId`, `description`, `proofPhotos`, `status` (pending/approved/rejected), `validationScore`, `validationDetails` (JSON), `contactEmail`, `contactPhone` |
| `ChatMessage` | `senderId`, `receiverId`, `itemId`, `message`, `isRead`, `createdAt` |
| `Conversation` | `itemId`, `itemTitle`, `otherUserId`, `lastMessage`, `lastMessageTime`, `unReadCount` |
| `Notification` | `userId`, `type`, `title`, `message`, `itemId`, `relatedUserId`, `isRead` |
| `UserProfile` | `userId`, `name`, `fullAddress`, `city`, `state`, `country` |
| `UserStats` | `lostCount`, `foundCount`, `karmaPoints` |
| `ItemStatus` | `active`, `claimed`, `matched`, `closed` |
| `ClaimStatus` | `pending`, `approved`, `rejected` |

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter 3.32+ (Dart 3.8+) — Web, iOS, Android, macOS |
| Backend | Serverpod 3.1 (Dart server framework) |
| Database | PostgreSQL 16 with pgvector extension for vector similarity search |
| Cache | Redis 6.2 |
| AI | Google Gemini 2.0 Flash Exp (vision/analysis), Gemini 1.5 Flash (safety), text-embedding-004 (768-dim vectors) |
| Auth | Serverpod IDP (built-in email/password identity provider) |
| Maps | Google Places API (address autocomplete, location details) |
| Routing | go_router 14+ |
| Animations | flutter_animate 4.5+ |
| Typography | Google Fonts (Poppins, Montserrat, Inter) |
| Containerization | Docker + Docker Compose |
| Cloud | Google Cloud Run |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) >= 3.32
- [Docker Desktop](https://www.docker.com/products/docker-desktop)
- Serverpod CLI:
  ```bash
  dart pub global activate serverpod_cli
  ```
- A **Google Gemini API key** — [Get one here](https://ai.google.dev/)
- A **Google Places API key** — [Enable it here](https://console.cloud.google.com/)

---

### Step 1 — Configure API Keys

Create `lost_and_found_server/config/passwords.yaml`:

```yaml
development:
  geminiApiKey: "YOUR_GEMINI_API_KEY_HERE"
```

Create/update `lost_and_found_flutter/assets/config.json`:

```json
{
  "serverUrl": "http://localhost:8080",
  "googlePlacesApiKey": "YOUR_GOOGLE_PLACES_API_KEY_HERE"
}
```

> **Warning:** Never commit `passwords.yaml` — it is already in `.gitignore`.

---

### Step 2 — Start Database & Cache

```bash
cd lost_and_found_server
docker compose up --build --detach
```

This starts:
- PostgreSQL 16 + pgvector on port `8090`
- Redis 6.2 on port `8091`
- Test instances on ports `9090` / `9091`

---

### Step 3 — Apply Database Migrations

Run this the **first time only** (or after pulling schema changes):

```bash
cd lost_and_found_server
dart run bin/main.dart --apply-migrations
```

---

### Step 4 — Start the Server

```bash
cd lost_and_found_server
dart run bin/main.dart
```

- Server API: `http://localhost:8080`
- Serverpod Insights dashboard: `http://localhost:8081`

---

### Step 5 — Run the Flutter App

**Option A — Development with hot reload:**

```bash
cd lost_and_found_flutter
flutter run -d chrome
```

**Option B — Build and embed into server:**

```bash
cd lost_and_found_flutter
flutter build web --base-href /app/ --wasm -o ../lost_and_found_server/web/app
```

Then visit `http://localhost:8080/app` after the server is running.

---

## Development Guide

### Regenerating Serverpod Code

After modifying any `.yaml` file in `lost_and_found_server/lib/src/protocol/`, regenerate the Dart models and client library:

```bash
cd lost_and_found_server
serverpod generate
```

This updates both the server-side generated models and the `lost_and_found_client` library used by Flutter.

### Running Tests

```bash
# Server tests
cd lost_and_found_server
dart test

# Flutter tests
cd lost_and_found_flutter
flutter test
```

### Code Analysis

```bash
dart analyze           # in server directory
flutter analyze        # in flutter directory
```

---

## Project Structure

```
lost_and_found_flutter/lib/
├── main.dart
├── routes.dart                       # go_router definitions
├── config/
│   └── theme.dart                    # Colors, spacing, typography
├── screens/
│   ├── interactive_landing_page.dart
│   ├── sign_in_screen.dart
│   ├── app_dashboard_page.dart
│   ├── report_lost_item_page.dart
│   ├── report_found_item_page.dart
│   ├── matching_results_page.dart
│   ├── item_comparison_page.dart
│   ├── claim_item_page.dart
│   ├── claim_result_page.dart
│   ├── my_claims_page.dart
│   ├── my_reports_page.dart
│   ├── chat_page.dart
│   ├── my_conversations_page.dart
│   ├── notifications_page.dart
│   ├── profile_page.dart
│   ├── search_lost_items_page.dart
│   ├── item_detail_page.dart
│   └── ... (21 screens total)
├── widgets/
│   ├── particle_network_bg.dart      # Animated canvas background
│   ├── navigation_bar.dart
│   ├── footer.dart
│   ├── item_card.dart
│   ├── photo_capture_widget.dart
│   └── photo_gallery.dart
└── services/
    ├── api_service.dart
    └── google_places_service.dart

lost_and_found_server/lib/src/
├── endpoints/
│   ├── items_endpoint.dart
│   ├── claims_endpoint.dart
│   ├── chat_endpoint.dart
│   ├── notifications_endpoint.dart
│   ├── user_profile_endpoint.dart
│   ├── user_stats_endpoint.dart
│   └── google_places_endpoint.dart
└── services/
    ├── agents/
    │   ├── vision_agent.dart          # Photo analysis + embeddings
    │   ├── matching_agent.dart        # Cosine similarity search
    │   ├── validation_agent.dart      # Photo-to-photo claim comparison
    │   ├── interrogation_agent.dart   # Q&A ownership verification
    │   ├── llm_guard.dart             # Safety and spam screening
    │   └── agent_types.dart
    ├── email_service.dart
    └── photo_storage_service.dart
```

---

## Environment Configuration

### `lost_and_found_server/config/passwords.yaml`

```yaml
development:
  geminiApiKey: "YOUR_GEMINI_API_KEY"

production:
  geminiApiKey: "YOUR_GEMINI_API_KEY"
```

### `lost_and_found_flutter/assets/config.json`

```json
{
  "serverUrl": "http://localhost:8080",
  "googlePlacesApiKey": "YOUR_GOOGLE_PLACES_API_KEY"
}
```

For production, update `serverUrl` to your deployed server URL.

---

## Deployment

### Google Cloud Run

A deployment script is included:

```bash
cd lost_and_found_server
./cloud-run-deploy.sh
```

### Docker (Self-Hosted)

```bash
cd lost_and_found_server
docker build -t agentguard-server .
docker compose up -d
```

### Flutter Web (Frontend)

```bash
cd lost_and_found_flutter
flutter build web --base-href /app/ --wasm -o ../lost_and_found_server/web/app
```

---

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Make changes; run `serverpod generate` if you modified protocol files
4. Verify code quality: `dart analyze` / `flutter analyze`
5. Commit: `git commit -m "feat: your feature description"`
6. Push: `git push origin feature/your-feature`
7. Open a Pull Request

---

*Built with Flutter, Serverpod, and Google Gemini AI*
