# Rally Stage & Pace Note Management Platform

A professional application for iPad, built with SwiftUI. Rally Stage & Pace Note Management Platform transforms the iPad into a digital pace note system, allowing co-drivers to create, manage, and annotate rally stage documents with Apple Pencil support, split-time tracking, GPS distance measurement, and iCloud synchronization.

---

## Table of Contents

- [Key Features](#key-features)
- [Technologies](#technologies)
- [Architecture](#architecture)
- [State Management](#state-management)
- [Navigation](#navigation)
- [Dependency Injection](#dependency-injection)
- [Project Structure](#project-structure)
- [Domain Models](#domain-models)
- [Cloud & Persistence](#cloud--persistence)
- [Subscriptions](#subscriptions)
- [Localization](#localization)
- [Getting Started](#getting-started)
- [Build and Test](#build-and-test)
- [Configuration](#configuration)
- [Contributing](#contributing)
- [License](#license)

---

## Key Features

- **Digital Pace Notes** — Create and edit rally stage documents with Apple Pencil using PencilKit. Supports multiple pages, undo/redo, and custom canvas tools.
- **Three Note Modes** — Switch between:
  - **Mode N** (Notes) — Standard pace note mode with line-based layout
  - **Mode R** (Rally) — Rally stage mode with chronometer, split times, and stage run selection
  - **Mode P** (Pages) — Page management mode for adding, reordering, and importing pages
- **Split Time Tracking** — Record split times during a stage with a built-in chronometer. Compare splits against reference data from previous runs.
- **GPS Distance Measurement** — Real-time total and partial distance tracking via CoreLocation, with support for both metric (km) and imperial (miles) units.
- **Chronometer** — Built-in timer with start/stop/reset functionality for stage timing.
- **Rally On Action** — Quick-access shortcut to jump directly into the active rally folder structure.
- **Active Documents** — Pin frequently used documents for quick access from the home screen.
- **Document Export** — Export annotated notes to PDF with cover page, headers, line backgrounds, split overlays, and page counters.
- **iCloud Sync** — All documents are stored in iCloud Drive using `SwiftCloudDrive`, enabling sync across devices and backup.
- **File Management** — Full folder hierarchy (Year → Championship → Rally → Stage), with copy, move, rename, search, and trash/restore functionality.
- **Personal Documents** — Separate document space for personal files independent of rally-specific content.
- **Custom Canvas Tools** — Configurable toolbar with pen, marker, eraser, line width selector, magic buttons, and icon stamps.
- **Stage Info** — Detailed stage metadata including ratings, tyre elections, tyre pressures/temperatures, descriptions, and audio files.
- **Co-driver Profile** — Customizable co-driver profile with logo that appears across the app.
- **Settings Templates** — Global settings templates that can be applied to individual documents.
- **Subscriptions** — StoreKit 2 in-app purchases with monthly, quarterly, and annual subscription tiers.
- **Version Monitoring** — Automatic App Store / TestFlight version checking with update prompts.
- **Network Monitoring** — Real-time network connectivity monitoring.
- **Orientation Locking** — Per-screen orientation management (portrait/landscape) with `AppDelegate`.
- **Custom Fonts** — Bundled fonts: Inter, Roboto Mono, Chivo Mono, and Droid Sans.
- **Lottie Animations** — Animated loading and page-add transitions.

---

## Technologies

| Category | Technology |
|---|---|
| **UI Framework** | SwiftUI |
| **Minimum iOS** | 17.0 |
| **Target Device** | iPad (primary), iPhone (secondary) |
| **Drawing** | PencilKit (`PKDrawing`, `PKInkingTool`) |
| **Cloud Storage** | SwiftCloudDrive (iCloud Drive wrapper) |
| **Cloud Key-Value** | `NSUbiquitousKeyValueStore` |
| **Secure Storage** | KeychainAccess |
| **Image Loading** | Kingfisher |
| **Navigation** | swiftui-navigation-stack (custom `NavigationStackCompat`) |
| **Animations** | lottie-ios |
| **Video** | YouTubePlayerKit |
| **Cloud Provider Abstraction** | CloudStorage |
| **In-App Purchases** | StoreKit 2 |
| **Location** | CoreLocation |
| **Networking** | `Network` framework (`NWPathMonitor`) |
| **Analytics** | Firebase (commented out, ready for integration) |
| **Dependency Injection** | Custom property-wrapper-based DI container |
| **Architecture** | Clean Architecture + MVVM |
| **Concurrency** | Swift Concurrency (`async/await`, `Task`, `TaskGroup`) |
| **Reactive** | Combine framework |

---

## Architecture

The project follows a **Clean Architecture** pattern with clear separation between three layers, combined with an **MVVM** pattern in the presentation layer.

```
┌─────────────────────────────────────────────────────┐
│                  PRESENTATION LAYER                  │
│  ┌─────────┐  ┌──────────┐  ┌─────────────────────┐  │
│  │  Views  │──│ ViewModels│──│  Use Cases (Domain) │  │
│  │ (SwiftUI)│  │ (States)  │  │  @Injected          │  │
│  └─────────┘  └──────────┘  └─────────────────────┘  │
│         │            │                    │          │
│    @EnvironmentObject  │            @Injected         │
│         │            │                    │          │
├─────────┼────────────┼────────────────────┼─────────┤
│         │   NAVIGATION ROUTER (ObservableObject)      │
├─────────┼────────────────────────────────────────────┤
│                  DOMAIN LAYER                         │
│  ┌──────────┐  ┌───────────┐  ┌──────────────────┐   │
│  │ UseCases │──│ Protocols  │  │  Monitors         │   │
│  │          │  │ (Contracts)│  │ (Cloud, Purchase,  │   │
│  │          │  │            │  │  Network, Version) │   │
│  └──────────┘  └───────────┘  └──────────────────┘   │
│         │                                              │
├─────────┼─────────────────────────────────────────────┤
│                  DATA LAYER                            │
│  ┌──────────────┐  ┌────────────┐  ┌───────────────┐  │
│  │ Repositories │──│ Providers   │  │  Data Sources  │  │
│  │ (File, Doc,  │  │ (Location,  │  │  (JSON, Key-  │  │
│  │  Settings,   │  │  Chrono,    │  │   chain, User- │  │
│  │  Trash, PDF) │  │  Time, etc) │  │   Defaults)   │  │
│  └──────────────┘  └────────────┘  └───────────────┘  │
└───────────────────────────────────────────────────────┘
```

### Presentation Layer (MVVM)

Each screen follows a consistent **View + State (ViewModel)** pattern:

- **View** (`*View.swift`) — A SwiftUI `View` struct that is purely declarative. It receives a `State` object via initializer and observes it with `@ObservedObject`. It also accesses shared objects via `@EnvironmentObject`.
- **State / ViewModel** (`*State.swift`) — An `@MainActor` `ObservableObject` class that holds all business logic and published state for the screen. It injects use cases via the `@Injected` property wrapper and communicates with the navigation router.

```
View (SwiftUI)  ──observes──▶  State (ObservableObject)  ──uses──▶  UseCase
      │                              │                               │
      │                              │                               ▼
 @EnvironmentObject            @Published vars              Repository / Provider
      │                              │                               │
      ▼                              ▼                               ▼
 NavigationRouter            UI State (binding)           CloudManager / Keychain / etc.
```

### Domain Layer

- **Use Cases** — Each use case is a small, single-responsibility class that orchestrates business logic. It declares a protocol (e.g., `GetDocumentDataUseCaseProtocol`) and an implementation (e.g., `GetDocumentDataUseCase`). Use cases inject repositories and other use cases via `@Injected`.
- **Protocols** — Repository and provider contracts are defined as protocols in `Domain/Protocols/`, decoupling the domain from the data layer.
- **Monitors** — Singleton `ObservableObject` classes that observe system-level state:
  - `CloudManager` — Manages iCloud Drive operations via `SwiftCloudDrive`
  - `PurchaseManager` — Manages StoreKit 2 subscriptions and entitlements
  - `NetworkMonitor` — Monitors network connectivity via `NWPathMonitor`
  - `CheckUpdate` (VersionMonitor) — Checks App Store / TestFlight for new versions

### Data Layer

- **Repositories** — Implement the domain protocols. Handle file I/O, document serialization (JSON), and cloud operations. `BaseFileRepository` provides shared file/folder operations; specialized repositories (`DocumentRepository`, `SettingsRepository`, `ArchivesRepository`, `TrashRepository`, `PDFRepository`) extend it.
- **Providers** — Wrap system frameworks:
  - `LocationProvider` — CoreLocation GPS tracking with Combine publishers for distance updates
  - `ChronometerProvider` — Timer-based chronometer with Combine publisher
  - `CurrentTimeProvider` — Current time abstraction
  - `SecureStoreProvider` — Keychain wrapper
  - `UserDefaultsProvider` — iCloud Key-Value Store wrapper
- **Data Sources** — Low-level wrappers around storage APIs:
  - `JsonDataSource` — JSON file read/write
  - `SecureDataSource` — KeychainAccess wrapper
  - `UserDefaultsDataSource` — `NSUbiquitousKeyValueStore` wrapper
  - `ImageDataSource` — Image loading/processing

---

## State Management

The app uses a **unidirectional state flow** built on SwiftUI's `ObservableObject` and Combine:

### View-Level State

| Mechanism | Usage |
|---|---|
| `@Published` | ViewModels expose mutable state as `@Published` properties. Views automatically re-render on change. |
| `@ObservedObject` | Views observe their ViewModel (passed via initializer). |
| `@StateObject` | The app entry point and root views own long-lived ViewModels (`SplashState`, `NavigationRouter`, `PurchaseManager`). |
| `@EnvironmentObject` | Shared objects injected through the view hierarchy: `NavigationRouter`, `AppDelegate`, `PurchaseManager`, `CloudManager`, `CheckUpdate`. |
| `@State` | Local view-only state (e.g., geometry, transient flags). |

### Reactive Bindings

- **Combine** is used extensively for reactive data flow:
  - `LocationProvider` exposes `totalDistancePublisher` and `partialDistancePublisher` via `CurrentValueSubject`
  - `ChronometerProvider` exposes `timePublisher` via `CurrentValueSubject`
  - `GetCanvasToolsUseCase` exposes `toolbarItems` and `canvasToolItems` publishers
  - `DocumentState` uses `Publishers.MergeMany` to reactively validate form fields
- **Swift Concurrency** (`async/await`, `Task`, `TaskGroup`) is used for all asynchronous operations (cloud I/O, document loading/saving, setup tasks).

### Communication Patterns

- **NotificationCenter** — Used for cross-module events (e.g., `notificationArchiveUpdated`, `notificationArchiveChanged`, `notificationPdfClosed`).
- **Delegates** — `NotesState` communicates with `CanvasState` via `NotesStateDelegate` and `CanvasStateDelegate` protocols, and with headers via `HeaderNotesDelegate`.
- **Singletons** — `CloudManager.shared`, `PurchaseManager.shared`, `CheckUpdate.shared` for system-level monitors.

---

## Navigation

Navigation is handled by a custom `NavigationRouter` (`ObservableObject`) that wraps the third-party `NavigationStackCompat` from the `swiftui-navigation-stack` package.

- The router is injected as an `@EnvironmentObject` throughout the view hierarchy.
- It defines a `NavigationRouterType` enum with all possible destinations (`.splash`, `.main`, `.pdf`, `.document`, `.notes`, `.settings`, `.appSettings`, `.profile`, `.templateSettings`, `.trash`).
- Navigation parameters are passed via a `NavigationParameters` dictionary with typed keys (`NavigationParameterKey`).
- The router provides `push()`, `back()`, and `set()` (pop to root then push) methods.
- The `AppDelegate` manages orientation locking per screen.

---

## Dependency Injection

A lightweight, custom DI container powers the entire app:

- **`Container`** — A generic IoC container with two retain policies:
  - `.default` — Creates a new instance on each resolve
  - `.strong` — Holds a singleton instance for the container's lifetime
- **`@Injected`** — A property wrapper that resolves dependencies from the container lazily.
- **`AppContainer`** — A singleton that configures all dependencies at launch via `injectDependencies(into:)`.
- **Registration** — Dependencies are registered in modular functions:
  - `CoreDI` — `ApplicationProtocol`, `BundleProtocol`
  - `MappersDI` — `DateFormatter`, `JSONEncoder`, `JSONDecoder`
  - `DataSourcesDI` — `JsonDataSource`, `Keychain`, `NSUbiquitousKeyValueStore`, `ImageDataSource`
  - `ProvidersDI` — `LocationProvider`, `ChronometerProvider`, `CurrentTimeProvider`, `SecureStoreProvider`, `UserDefaultsProvider`
  - `RepositoriesDI` — `DocumentRepository`, `SettingsRepository`, `ArchivesRepository`, `TrashRepository`, `PDFRepository`, `BaseFileRepository`, `DataValidationsRepository`
  - `UseCasesDI` — 30+ use cases covering document, settings, archive, trash, and rally operations

---

## Project Structure

```
RallyCodriver/
├── App/
│   ├── DI/                      # Dependency injection container & registrations
│   │   ├── AppContainer.swift
│   │   ├── Container.swift
│   │   ├── Injected.swift
│   │   └── Dependencies/        # Modular DI registration functions
│   ├── Extensions/             # Shared extensions (CGFloat, Collection, Data, Date, String, etc.)
│   ├── Protocols/              # Application-level protocols
│   ├── Info.plist
│   └── PrivacyInfo.xcprivacy
├── Data/
│   ├── DataSources/            # Low-level storage wrappers
│   ├── Mappers/                # JSON encoder/decoder/date formatter protocols
│   ├── Providers/              # System framework wrappers (Location, Chronometer, etc.)
│   └── Repositories/           # File & document repository implementations
├── Domain/
│   ├── Models/                 # Core domain models (ActiveArchive, RallyOnActionData, etc.)
│   ├── Monitor/                # System monitors (Cloud, Purchase, Network, Version)
│   ├── Protocols/              # Repository & provider contracts
│   └── UseCases/               # 30+ use cases for all business operations
├── Presentation/
│   ├── App/                    # @main entry point, AppDelegate, shared components & models
│   │   ├── Components/          # Reusable UI components (folders, popups, banners, etc.)
│   │   ├── Configurations/     # App configurations
│   │   ├── Extensions/         # Presentation-specific extensions
│   │   └── Models/             # View-level data models (DocumentData, NoteData, SettingsData, etc.)
│   ├── Router/                 # NavigationRouter
│   ├── Splash/                 # App setup & launch screen
│   ├── Main/                   # Tab bar container (Home, Documents, Settings)
│   │   └── Tabbar/
│   ├── Home/                   # Home screen with active documents & rally-on-action
│   ├── Document/               # Document creation/editing with cover & stage info
│   ├── Notes/                  # PencilKit canvas with tools, headers, magic buttons, pages
│   │   └── Components/
│   │       ├── Canvas/         # PencilKit drawing canvas
│   │       ├── CanvasScroll/   # Scrollable canvas container
│   │       ├── Header/         # Mode N, R, P headers with chronometer & GPS
│   │       ├── MagicButtons/   # Quick-action buttons
│   │       └── Pages/          # Page management & import
│   ├── PersonalDocuments/      # Personal document file browser
│   ├── Settings/               # Per-document settings (notebook, templates, trash, profile, contact)
│   ├── GlobalSettings/         # App-level global settings
│   └── Subscriptions/          # StoreKit 2 subscription paywall
├── Resources/
│   ├── Assets.xcassets/         # App icons & images
│   ├── Colors.xcassets/         # Custom color palette
│   ├── Fonts/                  # Inter, Roboto Mono, Chivo Mono, Droid Sans
│   ├── Lotties/                # Lottie animation JSON files
│   ├── Validations/            # Password validation rules (JSON)
│   ├── en.lproj/               # English localization
│   ├── es.lproj/               # Spanish localization
│   ├── ca.lproj/               # Catalan localization
│   ├── fr.lproj/               # French localization
│   └── it.lproj/               # Italian localization
├── RallyCodriver.entitlements  # iCloud, push notifications, ubiquity
└── RallyCodriver.xcodeproj/    # Xcode project
```

---

## Domain Models

| Model | Description |
|---|---|
| `DocumentData` | Root document entity containing stage data, note data, and settings |
| `StageData` | Rally stage metadata (year, championship, rally, driver, car, distance, cover info) |
| `NoteData` | Canvas pages, splits, canvas dimensions, orientation |
| `CanvasData` | Individual page with PencilKit drawing data, optional image, and icon stamps |
| `SettingsData` | Document settings with per-mode configuration (Mode N, R, P) |
| `NoteSettings` | Per-mode settings: orientation, scroll type, page settings, tools, magic buttons |
| `SplitData` / `SplitTime` | Split time tracking data |
| `StageRunData` | Individual stage run with number, time, distance |
| `CoverData` | Stage cover information with type and stage runs |
| `StageInfoData` | Detailed stage info: ratings, tyres, pressures, audio files |
| `ActiveArchive` | Pinned/active document reference |
| `RallyOnActionData` | Quick-access rally folder shortcut |
| `TrashArchive` | Soft-deleted archive reference |
| `CodriverProfileData` | User profile with logo image URL |

---

## Cloud & Persistence

The app uses a multi-layer persistence strategy:

| Storage | Purpose |
|---|---|
| **iCloud Drive** (via `SwiftCloudDrive`) | Primary document storage. All `.rc` files and folder hierarchies are stored in iCloud Drive container `iCloud.com.rallysolutions.rallycodriver` |
| **`NSUbiquitousKeyValueStore`** | Settings and small key-value data synced via iCloud |
| **Keychain** (via `KeychainAccess`) | Secure storage for sensitive data |
| **FileManager** | Local file operations (temporary files, attribute queries) |
| **Custom `.rc` file format** | Documents are serialized as JSON with a custom `DocumentData` structure, using the `.rc` file extension registered as a UTI |

### iCloud Container

- Container identifier: `iCloud.com.rallysolutions.rallycodriver`
- Document scope: Public (`NSUbiquitousContainerIsDocumentScopePublic = true`)
- Supported folder levels: Any depth
- Services: CloudDocuments

---

## Subscriptions

The app uses **StoreKit 2** for in-app subscriptions:

- **Products**: Annual, Quarterly, Monthly
- **Entitlement check**: `PurchaseManager.hasUnlockedPro`
- **Transaction monitoring**: Background task observing `Transaction.updates`
- **Conditional compilation**: `#if RC_SUSCRIPTIONS` flag controls whether subscription gating is active

---

## Localization

The app supports 5 languages:

| Language | Code |
|---|---|
| English | `en` |
| Spanish | `es` |
| Catalan | `ca` |
| French | `fr` |
| Italian | `it` |

All user-facing strings are defined in `Localizable.strings` files and accessed via `String` extensions.

---

## Getting Started

### Prerequisites

- **Xcode 15+** (recommended Xcode 16+)
- **iOS 17.0+** deployment target
- **iPad** (primary target; iPhone also supported)
- **Apple Developer account** with iCloud entitlements configured
- **CocoaPods or SPM** — Dependencies are managed via Swift Package Manager (SPM)

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd RallyCoDriver
   ```

2. Open the Xcode project:
   ```bash
   open RallyCodriver.xcodeproj
   ```

3. Resolve Swift Package dependencies (Xcode will prompt automatically on first open).

4. Configure signing:
   - Set your development team in the **Signing & Capabilities** tab
   - Ensure the iCloud container `iCloud.com.rallysolutions.rallycodriver` is registered to your developer account, or update it to your own

5. Select a target device (iPad recommended) and run (`⌘R`).

---

## Build and Test

### Build

```bash
xcodebuild -project RallyCodriver.xcodeproj -scheme RallyCodriver -sdk ipados build
```

### Run Tests

```bash
xcodebuild test -project RallyCodriver.xcodeproj -scheme RallyCodriver -destination 'platform=iOS Simulator,name=iPad Pro'
```

### Test Targets

- **RallyCodriverTests** — Unit tests (`com.rallyinnovation.RallyCodriverTests`)
- **RallyCodriverUITests** — UI tests (`com.rallyinnovation.RallyCodriverUITests`)

---

## Configuration

### Build Flags

| Flag | Description |
|---|---|
| `RC_SUSCRIPTIONS` | Enables subscription gating. When disabled, all Pro features are unlocked by default. |

### Entitlements

- **Push Notifications** (`aps-environment`): Development
- **iCloud**: CloudDocuments service with container `iCloud.com.rallysolutions.rallycodriver`
- **Ubiquity KV Store**: `$(TeamIdentifierPrefix)$(CFBundleIdentifier)`

### Background Modes

- `location` — Background GPS for distance tracking
- `remote-notification` — Push notification support

### Custom File Type

- **UTI**: `com.rallysolutions.rallycodriver.rc`
- **Extension**: `.rc`
- **Description**: Rally Codriver File
- **Conforms to**: `public.data`

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Commit your changes following the existing code style
4. Ensure all tests pass
5. Submit a pull request

### Code Style Guidelines

- Follow the existing **Clean Architecture + MVVM** pattern
- All ViewModels must be `@MainActor` `ObservableObject` classes
- Use `@Injected` for dependency injection — do not instantiate dependencies directly
- Define protocols for all use cases and repositories
- Keep views declarative and free of business logic
- Use Swift Concurrency (`async/await`) for asynchronous operations
- Localize all user-facing strings via `Localizable.strings`

---

