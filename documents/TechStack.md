<div align="center">
  <h1>Tech Stack Document</h1>
  <p><b>Volt Atelier Music Application</b></p>
</div>

---

## 1. System Architecture Overview
The Volt Atelier Music App follows a typical tiered architecture dividing responsibilities between a mobile client front-end and a RESTful API backend service connected to a NoSQL database.

```text
[ iOS / Android Client ]  <--->  [ Node.js / Express API ]  <--->  [ MongoDB Database ]
      (Flutter)                         (REST / JSON)                  (Mongoose ODM)
```

## 2. Frontend Specifications
### 2.1. Framework & Language
- **Framework:** Flutter (stable channel)
- **Language:** Dart 3.x

### 2.2. Audio Playback Management
- **Primary Audio Engine:** `just_audio` (Handles advanced audio features, gapless playback, and streaming buffers).
- **Background Playback Integration:** `just_audio_background` for OS-level lock screen hooks on iOS and Android.

### 2.3. UI / Theming & Architecture
- **State Management:** Native Flutter tools or Provider-based dependency injection for managing player state and authentication.
- **Theming Strategy:** Custom `AppTheme` extending `ThemeData`. Global fonts applied overriding default Material fonts using completely offline, bundled TTF files (`Manrope` and `Newsreader`).
- **Icons:** `lucide_icons` package for clean, consistent line-art vector icons.

## 3. Backend Specifications
### 3.1. Framework & Runtime
- **Runtime Environment:** Node.js (v18+)
- **Server Framework:** Express.js (v5.x)
- **Routing Structure:** Modular `express.Router` instances categorized by entity (e.g., `/api/users`, `/api/playlists`).

### 3.2. Data Storage
- **Database:** MongoDB
- **Object Data Modeling (ODM):** Mongoose (`mongoose v9.x`)
- **Purpose:** Document-oriented NoSQL storage allows flexible schemas for music metadata, heavily nested playlist documents, and rapid iteration.

### 3.3. Security & Authentication
- **Password Hashing:** `bcrypt` (v6.x) for secure storage of user passwords with proper salting.
- **Token Management:** `jsonwebtoken` (v9.x) for stateless, scalable user sessions. JWT tokens are passed via standard Bearer Auth HTTP headers.
- **CORS:** `cors` middleware configured for cross-origin frontend-to-backend communication.

### 3.4. Environment Management
- **Configuration:** `dotenv` handles injection of local secrets such as MongoDB URI, JWT secret keys, and port numbers without hardcoding them into the repository.

## 4. Development & Deployment Tools
- **Package Managers:** `npm` (Backend), `flutter pub` (Frontend).
- **Formatters / Linters:** `flutter analyze` for dart formatting, ESLint/Prettier for Javascript (recommended).

## 5. Security Posture
1. **API Endpoints:** Protected by an `auth` middleware that verifies the JWT token signatures before serving protected resources (library, playlists).
2. **Database Access:** MongoDB clusters restricted via IP whitelisting to the deployed production and staging node.js servers. No public internet access into DB.
3. **Environment Secrets:** Strictly excluded from version control.

---
*Document Version: 1.0.0* | *Author: Engineering Team*
