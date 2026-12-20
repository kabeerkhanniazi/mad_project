# Architecture, Navigation & Data-Flow Diagrams

All diagrams are written in Mermaid and render directly on GitHub. To export high-resolution PNGs for the presentation slides, paste each code block into [mermaid.live](https://mermaid.live).

## 1. Navigation map

The app defines 23 GoRouter routes (exceeding the 8-route course minimum). Every route except `/`, `/welcome` and `/login` is protected by the `authRedirect` guard in [`lib/app/router.dart`](../lib/app/router.dart), which sends signed-out users to `/login?from=...` and returns them to their requested route after signing in.

```mermaid
flowchart LR
  W["/ (Welcome)"] --> L["/login"]
  L -->|"signed in"| S["/home (Summary)"]
  G{{"authRedirect guard<br/>signed out -> /login?from=..."}}

  subgraph Tabs["Bottom navigation shell"]
    S
    T["/workouts (Train)"]
    C["/community (Community)"]
    H["/habits (Habits)"]
  end

  S --> R["/record (GPS)"] --> AD["/activities/:id"]
  S --> ST["/steps"]
  S --> P["/progress"]
  S --> WS["/summary (Weekly)"]
  S --> WA["/watch (Zero Luna BLE)"] --> HC["/heart/camera"]
  S --> SE["/settings"]

  T --> WL["/workouts/log"] --> EX["/exercises"] --> ED["/exercises/:id"]
  T --> WD["/workouts/:id"]

  C --> PD["/community/posts/:id"]
  C --> EV["/community/events/:id"]

  H --> HE["/habits/edit"]
  SE --> RS["/result/:kind"]

  G -.-> Tabs
```

**Why this matters:** One declarative router file maps every screen, supports deep links by ID (`/workouts/:id`, `/exercises/:id`, `/activities/:id`, `/community/posts/:id`, `/community/events/:id`), and enforces sign-in centrally instead of duplicating checks per screen.

## 2. Data flow — exercise catalogue with offline cache

One piece of data traced end to end, from the UI widget down to the REST API and Drift offline cache:

```mermaid
flowchart LR
  UI["ExerciseCatalogueScreen"] --> N["exerciseCatalogueProvider<br/>(ExerciseCatalogueNotifier)"]
  N --> U["GetExerciseCatalogue<br/>(use case)"]
  U --> R["ExercisesRepository<br/>(ExerciseRepositoryImpl)"]
  R --> API["WgerRemoteDataSource<br/>(http + Freezed models)"]
  R --> DB["ExerciseCacheDataSource<br/>(Drift cached_exercise_rows)"]
  API -->|"online: refresh cache"| DB
  API -.->|"offline / error: fallback"| DB
  DB --> B["OfflineBanner:<br/>showing exercises saved X ago"]
```

**How offline recovery works:** When the wger REST API is reachable, the repository saves the parsed Freezed records into Drift's `cached_exercise_rows` table. When the network drops, it falls back to that cached snapshot and surfaces a banner showing when the copy was last saved, plus a **Retry** button.

## 3. Clean Architecture & dependency injection

Dependencies point strictly inward toward `domain/`. [`lib/core/di/injection.dart`](../lib/core/di/injection.dart) (`get_it`) is the single place that wires concrete implementations, so tests swap in an in-memory Drift database and fakes with zero screen changes.

```mermaid
flowchart TB
  subgraph Pres["Presentation (lib/presentation)"]
    Screens["Screens & Design Widgets"]
    Providers["Riverpod Providers & Notifiers<br/>(AsyncValue loading / error / data)"]
    Screens -->|"ref.watch / ref.read"| Providers
  end

  subgraph Dom["Domain (lib/domain)"]
    UseCases["Use Cases<br/>(e.g. GetExerciseCatalogue, EstimatePulse, PlanReminders)"]
    Contracts["Repository & Service Contracts<br/>(Workouts, Habits, Exercises, Auth, Community, Watch, GPS, Steps, Pulse, Notifications)"]
    Entities["Plain Dart Entities"]
  end

  subgraph Data["Data (lib/data)"]
    Drift["Drift SQLite Repositories<br/>(schema v6 + exercise cache)"]
    Remote["WgerRemoteDataSource<br/>(REST + Freezed)"]
    Firebase["FirebaseAuthRepository &<br/>FirestoreCommunityRepository"]
    Device["Device & BLE Services<br/>(Geolocator, LunaWatch, CameraPulse, Pedometer, LocalNotifications)"]
  end

  DI["get_it<br/>(lib/core/di/injection.dart)"]

  Providers --> UseCases
  Providers --> Contracts
  UseCases --> Contracts
  Contracts --> Entities
  Drift -.->|"implements"| Contracts
  Remote -.->|"used by"| Drift
  Firebase -.->|"implements"| Contracts
  Device -.->|"implements"| Contracts
  DI -.->|"provides fakes in tests<br/>or real impls in main()"| Providers
```

**Why Riverpod + get_it:** Riverpod lets providers be read without `BuildContext` and turns Drift/Firestore streams into `AsyncValue` states automatically; `get_it` keeps repository and hardware service wiring in one file so unit, widget and integration tests run fully offline.
