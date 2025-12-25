# Lost and Found

This project is a [Serverpod](https://serverpod.dev/) application consisting of a Dart server and a Flutter frontend.

## Prerequisites

Before you begin, ensure you have the following installed:

-   [Flutter SDK](https://flutter.dev/docs/get-started/install)
-   [Docker Desktop](https://www.docker.com/products/docker-desktop) (required for the PostgreSQL database)
-   Serverpod CLI:
    ```bash
    dart pub global activate serverpod_cli
    ```

## Getting Started

Follow these steps to run the server and the Flutter application.

### 1. Start the Database

The server requires a PostgreSQL database, which is configured via Docker.

1.  Open a terminal and navigate to the server directory:
    ```bash
    cd lost_and_found_server
    ```
2.  Start the Docker containers:
    ```bash
    docker compose up --build --detach
    ```

### 2. Build Flutter App and Save in Server

1. Navigate to Flutter directory:
```bash 
cd ost_and_found_flutter
flutter build web --base-href /app/ --wasm -o ../lost_and_found_server/web/app
```
2. Build and Save Flutter app:
```bash 
flutter build web --base-href /app/ --wasm -o ../lost_and_found_server/web/app
```
### 3. Start the Server

Once the database is running, you can start the Serverpod server.

1.  Ensure you are still in the `lost_and_found_server` directory.
2.  **First Run Only:** If this is your first time running the project, apply the database migrations:
    ```bash
    dart run bin/main.dart --apply-migrations
    ```
3.  Start the server:
    ```bash
    dart run bin/main.dart
    ```

The server will be accessible at `http://localhost:8080`.

### 4. Run the Flutter App

Now you can run the Flutter application to connect to the server.

1.  Open a **new** terminal window.
2.  Navigate to the Flutter app directory:
    ```bash
    cd lost_and_found_flutter
    ```
3.  Run the app (e.g., in Chrome or a simulator):
    ```bash
    flutter run -d chrome
    ```

## Development Notes

-   **Generating Code:** If you modify the protocol files in `lost_and_found_server/lib/src/protocol`, you need to regenerate the Dart// filepath: /Users/dhrumil/code/lost_and_found/README.MD
