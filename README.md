# EventCrew

EventCrew is a mobile application designed to simplify event planning, crew management, and worker assignments for event production and technical teams.

Built with Flutter and Dart, the application follows a feature-first architecture with a clear separation between presentation, domain, and data layers.

## Project Status

**Version 0.1.0 — Portfolio Preview**

EventCrew is under active development. The current version focuses on event management, worker management, and local data persistence.

## Download

Try EventCrew on your Android device.

[![Download APK](https://img.shields.io/badge/Download-APK-2563EB?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Felixcl91/EventCrew/releases/download/v0.1.0/EventCrew-v0.1.0.apk)

[View release notes](https://github.com/Felixcl91/EventCrew/releases/tag/v0.1.0)

This version is an early development preview for portfolio purposes.

## Features

### Event Management

- Create, view, edit, and delete events.
- Manage event locations, clients, schedules, and contact information.
- Automatically calculate planned event end times.
- Assign multiple workers to an event.
- Manage event status: Pending, In Progress, Completed, and Cancelled.

### Worker Management

- Create, edit, and delete worker profiles.
- Manage contact information, specialties, and availability status.
- Search and select workers when organizing events.
- Prevent new assignments to inactive workers.

### Data Persistence

- Local SQLite database powered by Drift.
- Reactive data updates.
- Relational database constraints.
- Transactional event and worker assignment operations.
- Database schema migrations.
- Offline functionality.

### User Interface

- Material Design 3.
- Light and dark themes.
- Form validation.
- Loading, empty, and error states.
- Bottom navigation.

## Screenshots

### Event Management

<p align="center">
  <img src="screenshots/events.jpg" width="30%" alt="Event list" />
  <img src="screenshots/event_detail.jpg" width="30%" alt="Event details" />
  <img src="screenshots/event_form.jpg" width="30%" alt="Event form" />
</p>

### Worker Management and Assignments

<p align="center">
  <img src="screenshots/workers.jpg" width="30%" alt="Worker list" />
  <img src="screenshots/worker_form.jpg" width="30%" alt="Worker form" />
  <img src="screenshots/worker_selector.jpg" width="30%" alt="Worker selection" />
</p>

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application framework |
| Dart | Programming language |
| Riverpod | State management and dependency injection |
| GoRouter | Navigation and routing |
| Drift | Reactive database access |
| SQLite | Local data persistence |
| Material Design 3 | User interface |
| Flutter Test | Automated testing |

## Architecture

The project uses a feature-first architecture inspired by Clean Architecture principles.

```text
lib/
├── app/
│   ├── router/
│   ├── shell/
│   └── theme/
├── core/
│   ├── database/
│   ├── utils/
│   └── widgets/
└── features/
    ├── home/
    ├── events/
    ├── workers/
    ├── agenda/
    └── company/
```

The event and worker management features are organized into three layers:

- **Presentation:** Screens, widgets, providers, and UI state.
- **Domain:** Business entities and repository contracts.
- **Data:** Repository implementations, database access, and data mapping.

## Testing

The project includes 217 automated tests covering:

- Domain entities and business rules.
- Form validation.
- Database operations and constraints.
- Database migrations.
- Transaction rollback.
- Repository implementations.
- Riverpod providers and state management.
- Widget behavior.

Core workflows have also been manually tested on a physical Android device.

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android emulator or physical Android device

### Installation

```bash
git clone https://github.com/Felixcl91/EventCrew.git
cd EventCrew
flutter pub get
flutter run
```

### Run Tests

```bash
flutter test
```

### Static Analysis

```bash
flutter analyze
```

### Build Android APK

```bash
flutter build apk --release
```

## Roadmap

- [x] Project architecture and navigation
- [x] Light and dark themes
- [x] Local database integration
- [x] Worker management
- [x] Event management
- [x] Worker assignments
- [x] Event status management
- [ ] Multi-day event scheduling
- [ ] Working hours and break management
- [ ] Dynamic dashboard
- [ ] Calendar and event history
- [ ] Scheduling conflict detection
- [ ] Company profile
- [ ] WhatsApp and email integration

## Author

**Félix Cruz López**

Mobile Developer | Android | Kotlin | Jetpack Compose | Flutter | Dart

- GitHub: [Felixcl91](https://github.com/Felixcl91)
- Other project: [DevFinder](https://github.com/Felixcl91/DevFinder)
