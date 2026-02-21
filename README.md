# CivicLens MVP

CivicLens is the product app, and Reality ID Layer (RIL) is the core identity module for object anchors.

## Monorepo structure

- `apps/mobile`: Flutter MVP client app
- `apps/api`: Express API for anchor and comment flows
- `packages/ril-core`: In-memory RIL core logic
- `packages/types`: Shared TypeScript DTO types

## Prerequisites

- Node.js 20+
- npm 10+

## Setup (Windows PowerShell)

```powershell
npm install
```

## Run API

```powershell
npm run dev:api
```

API starts at `http://localhost:3001`.

## Run Flutter mobile MVP

```powershell
cd apps/mobile
flutter pub get
flutter run
```

Default API base URL in app:

- Android emulator: `http://10.0.2.2:3001`
- Windows/iOS simulator: `http://127.0.0.1:3001`

## MVP endpoints

- `POST /anchors` with `{ "title": "Bus Stop A", "lat": 35.0, "lon": 139.0 }`
- `POST /comments` with `{ "anchorId": "...", "text": "Useful note" }`
- `GET /anchors/nearby?lat=35.0&lon=139.0&radius=100`
- `GET /anchors/:id/comments`

## Build

```powershell
npm run build
```

Flutter build/analyze is run separately inside `apps/mobile`.
