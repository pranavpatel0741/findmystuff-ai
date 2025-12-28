# Lost and Found - Complete Setup and Testing Guide

**For**: New developers joining the project  
**Last Updated**: December 28, 2024

> [!IMPORTANT]
> **Database Reset**: The database was reset on Dec 28, 2024 to apply clean migrations for the full matching workflow. All previous test data has been cleared. The system now includes:
> - Extended Claims table with verification fields
> - MatchConfirmation table for linking matched items
> - Semantic search using Matching Agent
> - Automatic matching suggestions after item upload

This guide will walk you through setting up the Lost and Found application from scratch and testing all features.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Initial Setup](#initial-setup)
3. [Starting the Application](#starting-the-application)
4. [Testing with cURL](#testing-with-curl)
5. [Testing with Frontend](#testing-with-frontend)
6. [New Features - Matching Workflow](#new-features---matching-workflow)
7. [Troubleshooting](#troubleshooting)
8. [Quick Reference](#quick-reference)

---

## Prerequisites

### Required Software

Install these before starting:

1. **Flutter SDK** (3.0+)
   ```bash
   # Verify installation
   flutter --version
   ```

2. **Dart SDK** (3.0+)
   ```bash
   # Verify installation
   dart --version
   ```

3. **Docker Desktop**
   ```bash
   # Verify installation
   docker --version
   docker compose version
   ```

4. **Serverpod CLI**
   ```bash
   # Install
   dart pub global activate serverpod_cli
   
   # Verify installation
   serverpod --version
   ```

### Required API Keys

- **Gemini API Key**: Get from [Google AI Studio](https://makersuite.google.com/app/apikey)

---

## Initial Setup

### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd lost_and_found
```

### Step 2: Configure Secrets

Create/edit `lost_and_found_server/config/passwords.yaml`:

```yaml
development:
  # Database password (from docker-compose.yaml)
  database: 'Tf4cbVx9CDeP49cSkZBwLo_TmoT4TSTg'
  
  # Redis password (from docker-compose.yaml)
  redis: 'PaxSeWFpR9Dr091WeW9Uihj7a_a0_76m'
  
  # YOUR GEMINI API KEY HERE
  geminiApiKey: 'YOUR_API_KEY_HERE'
  
  # Authentication secrets (can keep these for development)
  jwtRefreshTokenHashPepper: 'dev_pepper_change_in_production_12345678'
  jwtHmacSha512PrivateKey: 'dev_secret_key_change_in_production_abcdefghijklmnopqrstuvwxyz123456'
  serviceSecret: 'dev_service_secret_change_in_production_xyz'
  emailSecretHashPepper: 'dev_email_pepper_change_in_production_12345678'

# Test and production configs...
test:
  database: 'CuCSbQ2njkBwGA84Y8kQuTIArkwSgDR7'
  redis: 'ljOw2XHFx8truA6ByjqAEgU-CnIEZPPS'
  emailSecretHashPepper: 'NFI-ndG7Xkwdbx4F_WH6cWgv6hsk0db3'
  jwtHmacSha512PrivateKey: 'pmycqpeLvsca504fyKLd4e7_n5b2Q0Xn'
  jwtRefreshTokenHashPepper: 'AD6xr2kwtl0bQKVQ5iyrkHHN97PJdDt4'
```

> ⚠️ **Important**: Replace `YOUR_API_KEY_HERE` with your actual Gemini API key!

### Step 3: Start Docker Services

```bash
cd lost_and_found_server
docker compose up --build --detach
```

**Expected output**:
```
✔ Container lost_and_found_server-postgres-1       Running
✔ Container lost_and_found_server-redis-1          Running
✔ Container lost_and_found_server-postgres_test-1  Running
✔ Container lost_and_found_server-redis_test-1     Running
```

**Verify services are running**:
```bash
docker compose ps
```

### Step 4: Generate Serverpod Code

```bash
# Still in lost_and_found_server directory
serverpod generate
```

**Expected output**:
```
✓ Generating code (4.9s)
✅ Done.
```

This generates:
- Server protocol classes
- Client protocol classes
- Database models

### Step 5: Apply Database Migrations

```bash
dart run bin/main.dart --apply-migrations
```

**Expected output**:
```
SERVERPOD version: 3.1.1
runMode: development
Latest database migration already applied.
✔ WebServer listening on http://localhost:8082
```

Press `Ctrl+C` to stop after migrations are applied.

---

## Starting the Application

### Terminal 1: Start the Server

```bash
cd lost_and_found_server
dart run bin/main.dart
```

**Expected output**:
```
SERVERPOD version: 3.1.1
runMode: development
serverId: default
role: monolith
SERVERPOD initialized
✔ WebServer listening on http://localhost:8082
```

**Server URLs**:
- API Server: `http://localhost:8080`
- Web Server: `http://localhost:8082`
- Insights Server: `http://localhost:8081`

**Keep this terminal running!**

### Terminal 2: Start the Flutter App

```bash
cd lost_and_found_flutter
flutter run -d chrome
```

**Expected output**:
```
Launching lib/main.dart on Chrome in debug mode...
✔ Built build/web/main.dart.js

Flutter run key commands.
r Hot reload. 🔥🔥🔥
R Hot restart.
```

**The app will open in Chrome automatically.**

**Keep this terminal running!**

---

## Testing with cURL

Open a **third terminal** for testing API endpoints.

### Test 1: Vision Agent Basic Test

**Purpose**: Verify Gemini API connection and embedding generation

```bash
curl -X POST http://localhost:8080/items/testVisionAgent \
  -H "Content-Type: application/json" \
  -d '{}'
```

**Expected Response**:
```json
"✅ SUCCESS! Vision Agent is working!
API Key: Valid
Embedding size: 768 dimensions
Gemini API: Connected"
```

✅ **Success**: Vision Agent is configured correctly  
❌ **Error**: Check Gemini API key in `passwords.yaml`

---

### Test 2: Vision Agent with Image

**Purpose**: Test image analysis capabilities

```bash
curl -X POST http://localhost:8080/items/testVisionWithImage \
  -H "Content-Type: application/json" \
  -d '{"imageUrl": "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800"}'
```

**Expected Response**:
```
✅ SUCCESS! Vision Analysis Complete:

Item Type: backpack
Brand: LEVEL8
Color: dark navy blue
Material: fabric

Unique Features:
  (detected features...)

Damage Marks:
  (detected damage...)

Hidden Details:
  • contents: unknown
  • serialNumbers: none visible
  • customizations: none visible
```

**Try different images**:
- Wallet: `https://images.unsplash.com/photo-1627123424574-724758594e93?w=800`
- Phone: `https://images.unsplash.com/photo-1585060544812-6b45742d762f?w=800`

---

### Test 3: Matching Agent

**Purpose**: Test semantic search capabilities

```bash
curl -X POST http://localhost:8080/items/testMatchingAgent \
  -H "Content-Type: application/json" \
  -d '{"query": "black Nike backpack"}'
```

**Expected Response**:
```
"Matching Agent Test: Found X items for \"black Nike backpack\""
```

**Try different queries**:
```bash
# Search for wallet
curl -X POST http://localhost:8080/items/testMatchingAgent \
  -H "Content-Type: application/json" \
  -d '{"query": "brown leather wallet"}'

# Search for phone
curl -X POST http://localhost:8080/items/testMatchingAgent \
  -H "Content-Type: application/json" \
  -d '{"query": "iPhone with black case"}'
```

---

### Test 4: Upload Item with Vision Analysis

**Purpose**: Test the complete upload flow

**Note**: You'll need a base64-encoded image. Here's how to create one:

```bash
# Convert an image to base64 (macOS/Linux)
base64 -i path/to/your/image.jpg | tr -d '\n' > image_base64.txt
```

Then use it in the API call:

```bash
curl -X POST http://localhost:8080/items/uploadItemWithVision \
  -H "Content-Type: application/json" \
  -d '{
    "itemType": "backpack",
    "photoBase64List": ["'$(cat image_base64.txt)'"],
    "location": "Library 3rd Floor",
    "finderContact": "test@example.com",
    "reportType": "found"
  }'
```

**Expected Response**:
```json
{
  "id": 1,
  "type": "found",
  "title": "backpack",
  "description": "...",
  "category": "backpack",
  "location": "Library 3rd Floor",
  "status": "active",
  ...
}
```

---

### Test 5: Search Items

**Purpose**: Test basic search functionality

```bash
curl -X POST http://localhost:8080/items/search \
  -H "Content-Type: application/json" \
  -d '{
    "category": "backpack",
    "limit": 10,
    "offset": 0
  }'
```

**Expected Response**:
```json
[
  {
    "id": 1,
    "title": "backpack",
    "category": "backpack",
    "location": "Library 3rd Floor",
    ...
  }
]
```

---

## Testing with Frontend

### Test 1: Report a Found Item

1. **Open the app** in Chrome (should already be running)

2. **Navigate to "Report Found Item"**
   - Click the "Report Found" button on the home page
   - Or use the navigation menu

3. **Fill out the form**:
   - **Title**: "Black Backpack"
   - **Category**: Select "Backpack" or "Other"
   - **Description**: "Found near the library entrance"
   - **Location**: "Library 3rd Floor"
   - **Date**: Select today's date

4. **Add Photos**:
   - Click "Add Photos" button
   - Select 1-3 photos of an item
   - Watch the upload progress

5. **Submit**:
   - Click "Submit Report"
   - Wait for AI analysis (5-10 seconds)

6. **Verify in Server Logs**:
   ```
   📸 Uploading FOUND item with 1 photos...
   ✅ FOUND item saved with ID: 1
   ```

7. **Check the result**:
   - You should see a success message
   - The item should appear in "My Reports"

---

### Test 2: Report a Lost Item

1. **Navigate to "Report Lost Item"**

2. **Fill out the form** (same as above)

3. **Add Photos** of the lost item

4. **Submit and verify**:
   - Check server logs for:
     ```
     📸 Uploading LOST item with 1 photos...
     ✅ LOST item saved with ID: 2
     ```

---

### Test 3: Search for Items

1. **Navigate to "Search Items"**

2. **Enter search criteria**:
   - **Query**: "black backpack"
   - **Category**: "Backpack" (optional)
   - **Location**: "Library" (optional)

3. **Click "Search"**

4. **Verify results**:
   - Should show items matching your search
   - Items should be ranked by relevance (semantic matching)

---

### Test 4: View Item Details

1. **Click on any item** from search results or "My Reports"

2. **Verify details page shows**:
   - Item photos
   - Title and description
   - Category and location
   - Date reported
   - Status (active/claimed/matched)

3. **Test claim functionality** (if applicable):
   - Click "Claim This Item"
   - Fill out claim form
   - Submit claim

---

### Test 5: View My Reports

1. **Navigate to "My Reports"**

2. **Verify your reported items appear**:
   - Both lost and found items
   - Correct status for each
   - Photos display correctly

3. **Test filtering**:
   - Filter by "Lost" or "Found"
   - Filter by status

---

## Monitoring and Debugging

### Watch Server Logs

In Terminal 1 (server), watch for:

```
✅ Good signs:
📸 Uploading FOUND/LOST item with X photos...
✅ Gemini API key found: AIzaSy...
✅ Embedding generated: 768 dimensions
✅ FOUND/LOST item saved with ID: X

❌ Error signs:
❌ ERROR: Gemini API key not found
❌ Failed to connect to the database
❌ Upload failed: <error message>
```

### Check Flutter Console

In Terminal 2 (Flutter), watch for:

```
✅ Good signs:
🚀 REPORT FOUND ITEM - Using Vision Agent
📷 Compressing photo 1/1...
✅ Photo 1: 2.5 MB → 0.8 MB
✅ Found item analyzed!

❌ Error signs:
❌ Error: <error message>
Server error: 500
```

### Check Browser Console

Open Chrome DevTools (F12) and check Console tab for:
- Network errors
- JavaScript errors
- API response details

---

## New Features - Matching Workflow

### Semantic Search (AI-Powered)

The search now uses the Matching Agent for semantic matching instead of simple keyword search.

**Test semantic search**:
```bash
curl -X POST http://localhost:8080/items/searchWithMatching \
  -H "Content-Type: application/json" \
  -d '{"searchQuery": "blue bag", "limit": 10}'
```

**How it works**:
- Converts search query to 768-dimensional embedding
- Compares with all stored item embeddings
- Returns items ranked by semantic similarity
- Finds matches even with different wording (e.g., "blue bag" matches "navy backpack")

### Automatic Matching Suggestions

After reporting a lost or found item, the system automatically finds similar items of the opposite type.

**What happens**:
1. User reports a FOUND item
2. Vision Agent analyzes the photo
3. Matching Agent searches for similar LOST items
4. Top 5 suggestions returned in API response

**API Response structure**:
```json
{
  "item": { /* saved item */ },
  "analysis": { /* Vision Agent analysis */ },
  "matchingSuggestions": [ /* array of matching items */ ]
}
```

### Claim/Verification Workflow (Database Ready)

The database now supports full claim verification:

**New tables**:
- `claims` - Extended with verification fields (description, proof photos, contact info)
- `match_confirmations` - Links matched lost/found items

**Status**: Backend endpoints for claim creation and approval are ready to be implemented.

---

## Complete End-to-End Workflow Testing

This section guides you through testing the **complete matching workflow** from account creation to viewing matched items.

### Step 1: Create User Account & Sign In

**Important**: Since the database was reset on Dec 28, 2024, there are no existing accounts. You must create a new account first.

1. Open the app in Chrome (http://localhost:XXXX - Flutter will show the URL)
2. Click **"Get Started"** or **"Sign In"**
3. Click **"Sign Up"** to create a new account
4. Enter:
   - Email: `test@example.com`
   - Password: `Test123!@#` (must meet requirements)
   - Full name: `Test User`
5. Click **"Create Account"**
6. Sign in with your credentials

**Verification**: You should see the Dashboard with "Welcome, Test User!"

---

### Step 2: Report a Lost Item

Test the **Lost Item** flow with AI Vision Agent analysis.

1. From Dashboard, click **"Report Lost Item"**
2. Fill out the form:
   - **Item Name**: `Black Backpack`
   - **Category**: Select `Bag/Backpack`
   - **Description**: `Nike black backpack with laptop compartment`
   - **Location**: `Library 3rd Floor`
   - **Date**: Select today's date
3. **Add Photo**: Click "Add Photo" and upload any backpack image
4. Click **"Submit Report"**

**What Happens:**
- ✅ Server runs **Vision Agent** to analyze the photo
- ✅ Extracts: item type, brand, color, material, unique features
- ✅ Generates 768-dim embedding for semantic search
- ✅ Searches for matching FOUND items
- ✅ Saves item with **your user ID** (not hardcoded anymore!)

**Expected Result:**
- You see the **Matching Results Page**
- Shows "0 potential matches" (empty state) - because no FOUND items exist yet
- Success message with green checkmark
- Buttons to return to dashboard

**Check Server Logs:**
```bash
# You should see in the server terminal:
📸 Uploading LOST item with 1 photos...
🎨 Vision Agent Analysis:
  📦 Item Type: backpack
  🏷️  Brand: Nike
  🎨 Color: black
✅ LOST item saved with ID: 1
```

---

### Step 3: Report a Found Item

Now test the **opposite type** to trigger matching.

1. Navigate to **"Report Found Item"**
2. Fill out the form:
   - **Item Name**: `Dark Blue Bag`
   - **Category**: Select `Bag/Backpack`
   - **Description**: `Navy blue backpack found on campus`
   - **Location**: `Library 2nd Floor`
   - **Date**: Select today
3. **Add Photo**: Upload another backpack image
4. Click **"Submit Report"**

**What Happens:**
- ✅ Vision Agent analyzes the photo
- ✅ Generates embedding
- ✅ **Matching Agent** searches for similar LOST items using semantic similarity
- ✅ Finds the backpack you reported in Step 2!

**Expected Result:**
- **Matching Results Page** shows "We found 1 potential LOST match!"
- Match card displays:
  - Photo of the lost item
  - Match score (e.g., 95% with 5 stars)
  - Location, date, description
  - "Tap to compare details" button

**Check Server Logs:**
```bash
✅ FOUND item saved with ID: 2
🔍 Getting matching suggestions for item 2
✅ Found 1 potential matches
```

---

### Step 4: Compare Items Side-by-Side

Test the **Item Comparison Page**.

1. On the Matching Results page, **click on the match card**
2. You should see the **Item Comparison Page**

**What You'll See:**
- **Match Score Header**: Shows "92% Match Confidence" with stars
- **Side-by-Side Layout** (desktop) or **Stacked** (mobile):
  - **Left/Top**: YOUR item (marked "YOUR ITEM")
  - **Right/Bottom**: THEIR item
- **Photo** of both items
- **Details**: Title, location, date, description
- **AI Analysis** (for your item):
  - Item Type, Brand, Color, Material
  - Unique Features list
- **Action Buttons**:
  - "Not a Match" - goes back
  - "This is a Match!" - shows "coming soon" (claim flow not yet built)

**Try It:**
- Click **"Not a Match"** → Returns to matching results
- Click **"This is a Match!"** → Shows SnackBar "Claim feature coming soon!"

---

### Step 5: View Your Reports

Test **user data isolation** - you should only see YOUR items.

1. Go to **"My Reports"** from the dashboard
2. **Expected**: You see the 2 items YOU reported (lost + found)
3. **Not Shown**: Items from other users (when multi-user testing)

**Verification:**
```sql
# Connect to database
docker exec -it lost_and_found_server-postgres-1 psql -U postgres -d lost_and_found

# View items - should show reporterId matching your user ID
SELECT id, type, title, location, "reporterId" FROM items;

# View your user ID
SELECT id, "userName", email FROM serverpod_user_info;
```

---

### Step 6: Test Semantic Search

Test the **AI-powered semantic search** (not just keyword matching).

1. Go to **"Search Lost Items"**
2. Try these semantic searches:
   - Search for `"blue bag"` → Should find "Black Backpack" or "Navy backpack"
   - Search for `"laptop case"` → Should find backpack (if it has laptop compartment)
   - Search for `"school bag"` → Should find backpack items

**How It Works:**
- Converts your search query to 768-dim embedding
- Compares with all item embeddings using cosine similarity
- Returns semantically similar items (not just keyword matches!)

---

### Step 7: Multi-User Testing (Optional)

Test that **users are isolated** from each other.

**In Private/Incognito Window:**
1. Create a second account: `user2@example.com`
2. Sign in as User 2
3. Report a lost item
4. Go to **"My Reports"**
   - **Expected**: Only see User 2's items
   - **Not Shown**: User 1's items

**Verification:**
- Each user has their own isolated data
- User 1 cannot see User 2's items in "My Reports"
- But matching WILL show items from other users (that's the point!)

---

## Where Is My Data Stored?

### Database Location

All data is saved in **PostgreSQL** running in Docker:

**Connection Details:**
- Host: `localhost:8090`
- Database: `lost_and_found`
- Username: `postgres`
- Password: (check `passwords.yaml`)

### Tables & Data

| Table | What's Stored |
|-------|---------------|
| `serverpod_user_info` | User accounts (id, email, username) |
| `user_profiles` | Profile details (name, bio, contact) |
| `serverpod_email_auth` | Authentication (hashed passwords) |
| `items` | Lost/found items with photos, AI analysis, embeddings |
| `claims` | Claim requests on items |
| `match_confirmations` | Confirmed lost-found matches |

### View Your Data

```bash
# Connect to PostgreSQL
docker exec -it lost_and_found_server-postgres-1 psql -U postgres -d lost_and_found

# View all your items (replace 1 with your actual user ID)
SELECT id, type, title, location, "reporterId", "createdAt" 
FROM items 
WHERE "reporterId" = 1;

# View all users
SELECT id, "userName", email FROM serverpod_user_info;

# View Vision Agent analysis for an item
SELECT id, title, "aiAnalysis" FROM items WHERE id = 1;

# Exit
\q
```

### Data Persistence

- **Data persists** even after restarting Docker/server
- Stored in Docker volume: `lost_and_found_server_lost_and_found_data`
- To **wipe data**: `docker compose down -v` (deletes all data!)

---

## Troubleshooting

### Server Won't Start

**Error**: `Failed to connect to the database`

**Solution**:
```bash
# Check Docker services
docker compose ps

# Restart Docker services
docker compose down
docker compose up --build --detach

# Verify config/development.yaml has:
database:
  host: localhost
  port: 8090
```

---

**Error**: `Gemini API key not found`

**Solution**:
1. Check `config/passwords.yaml` has `geminiApiKey`
2. Restart the server to reload config
3. Verify API key is valid at [Google AI Studio](https://makersuite.google.com/)

---

### Flutter App Won't Compile

**Error**: `Type 'Item' not found`

**Solution**:
```bash
# Regenerate Serverpod code
cd lost_and_found_server
serverpod generate

# Clean Flutter build
cd ../lost_and_found_flutter
flutter clean
flutter pub get
flutter run -d chrome
```

---

### Vision Agent Fails

**Error**: `Gemini API error: 429`

**Solution**: Rate limit exceeded. Wait a few minutes and try again.

---

**Error**: `Gemini API error: 400`

**Solution**: Invalid image format or size. Try:
- Smaller image (< 5MB)
- Different format (JPEG, PNG)
- Valid image URL

---

### No Items Found in Search

**Possible causes**:
1. No items uploaded yet → Upload some test items first
2. Database empty → Check server logs for successful uploads
3. Search query too specific → Try broader terms

---

## Quick Reference

### Current Feature Status (December 28, 2024)

✅ **Working Features:**
- User authentication (sign up, sign in, sign out)
- Report lost/found items with photo upload
- AI Vision Agent (analyzes photos, extracts details)
- Semantic search using Matching Agent (AI-powered, not keyword)
- Automatic matching suggestions after upload
- Matching Results Page (shows potential matches)
- Item Comparison Page (side-by-side with match score)
- User data isolation (each user sees only their items)

🚧 **In Progress:**
- Claim/Contact workflow (shows "coming soon")
- Email notifications
- Match confirmation flow

### Database Status

✅ **Current State**: Fresh database (reset Dec 28, 2024)
✅ **Tables**: items (with AI analysis), claims, match_confirmations, users, auth
✅ **User Data**: Properly isolated by reporterId

### Quick Start Commands

```bash
# Terminal 1: Start Backend
cd lost_and_found_server

# Start Docker (PostgreSQL + Redis)
docker compose up --build --detach

# Start Serverpod Server
dart run bin/main.dart

# Terminal 2: Start Frontend
cd lost_and_found_flutter

# Start Flutter Web App
flutter run -d chrome
```

### First Time Setup Only

```bash
# After creating protocol files or modifying database schema
cd lost_and_found_server

# Generate Dart code from protocol files
serverpod generate

# Create database migration
serverpod create-migration

# Apply migration to database
dart run bin/main.dart --apply-migrations
```

### Reset Database (WARNING: Deletes All Data)

```bash
cd lost_and_found_server
docker compose down -v
docker compose up --build --detach
serverpod create-migration
dart run bin/main.dart --apply-migrations
```

### Test All Features

```bash
# Test Vision Agent
curl -X POST http://localhost:8080/items/testVisionAgent \
  -H "Content-Type: application/json" -d '{}'

# Test Matching Agent
curl -X POST http://localhost:8080/items/testMatchingAgent \
  -H "Content-Type: application/json" \
  -d '{"query": "black backpack"}'

# Test Vision with Image
curl -X POST http://localhost:8080/items/testVisionWithImage \
  -H "Content-Type: application/json" \
  -d '{"imageUrl": "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800"}'

# Test Semantic Search
curl -X POST http://localhost:8080/items/searchWithMatching \
  -H "Content-Type: application/json" \
  -d '{"searchQuery": "blue bag", "limit": 10}'
```

### Access Database

```bash
# Connect to PostgreSQL
docker exec -it lost_and_found_server-postgres-1 psql -U postgres -d lost_and_found

# Useful queries
\dt  # List all tables
SELECT * FROM serverpod_user_info;  # View users
SELECT id, type, title, "reporterId" FROM items;  # View items
\q  # Exit
```

### Stop Everything

```bash
# Stop Flutter (Terminal 2)
Press 'q' in Flutter terminal

# Stop Server (Terminal 1)
Press Ctrl+C

# Stop Docker
cd lost_and_found_server
docker compose down
```

### Reset Database (Development Only)

```bash
# WARNING: This deletes all data!
cd lost_and_found_server
docker compose down -v
docker compose up --build --detach
dart run bin/main.dart --apply-migrations
```

### Quick Test Commands

```bash
# Test Vision Agent
curl -X POST http://localhost:8080/items/testVisionAgent \
  -H "Content-Type: application/json" -d '{}'

# Test Matching Agent
curl -X POST http://localhost:8080/items/testMatchingAgent \
  -H "Content-Type: application/json" \
  -d '{"query": "black backpack"}'

# Test with sample image
curl -X POST http://localhost:8080/items/testVisionWithImage \
  -H "Content-Type: application/json" \
  -d '{"imageUrl": "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800"}'
```

---

## Important URLs

- **API Server**: http://localhost:8080
- **Web Server**: http://localhost:8082
- **Flutter App**: http://localhost:8082/app/ (after building)
- **Insights Server**: http://localhost:8081
- **PostgreSQL**: localhost:8090
- **Redis**: localhost:8091

---

## Next Steps

After completing this guide, you should have:
- ✅ Server running and connected to database
- ✅ Flutter app running in Chrome
- ✅ Vision Agent working (tested with cURL)
- ✅ Matching Agent working (tested with cURL)
- ✅ Uploaded test items via frontend
- ✅ Searched for items via frontend

**You're ready to start developing!** 🚀

For more details, see:
- `README.MD` - Project overview
- `walkthrough.md` - Configuration details
- `vision_agent_analysis_demo.md` - AI analysis examples

---

## Getting Help

If you encounter issues not covered here:

1. Check server logs (Terminal 1)
2. Check Flutter console (Terminal 2)
3. Check browser console (F12)
4. Review the troubleshooting section above
5. Ask the team for help!

**Happy coding!** 👨‍💻👩‍💻
