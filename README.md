# TropicaGuide

## Mobile Application Development - Project 2

### Team Members
- Maya Cockerham
- Liban Hassan

## Project Overview

TropicaGuide is a Flutter travel planning application that allows travelers to create, organize and share trips. The application combines Firebase services, collaborative trip management and a constraint-based recommendation system.

## Features

- User registration and authentication
- Persistent private trips
- Trip creation, editing and deletion
- Budget management
- Dated itinerary activities
- Drag-and-drop itinerary reordering
- Scheduling conflict detection
- Activity search by location, category and budget
- Collaborative trip invitations
- Editor and viewer permissions
- Real-time Firestore synchronization
- Reusable checklists with task assignments
- Checklist reset and restoration
- Shared packing lists with duplicate protection
- Traveler profiles and preferences
- AI-assisted activity recommendations
- Baseline recommendation comparison

## Technology Stack

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Analytics
- Firebase Remote Config
- Firebase Crashlytics
- Firebase Cloud Messaging
- Git and GitHub

## Installation and Setup

Prerequisites:
- Flutter SDK
- Android SDK or Chrome
- Internet connection
- Access to the configured Firebase project

Clone the repository:

    git clone https://github.com/mcockerham26/tropicaguide.git
    cd tropicaguide
    flutter pub get

Run on Android:

    flutter run

Run on Chrome:

    flutter run -d chrome

Run automated tests:

    flutter test

Build the Android release APK:

    flutter build apk --release

The APK is generated at:

    build/app/outputs/flutter-apk/app-release.apk

## Firebase Integration

Firebase Authentication manages traveler accounts and authentication state.

Cloud Firestore stores user profiles, trips, itinerary activities, checklists, packing items and membership permissions.

Firestore security rules restrict access to authorized travelers and distinguish between editor and viewer permissions.

Firebase Analytics records application startup events.

Firebase Remote Config retrieves a configurable welcome message with a local default.

Firebase Crashlytics initializes Android error reporting.

Firebase Cloud Messaging initializes Android messaging permissions and device registration.

## Featured AI Logic

The application implements a local constraint-based recommendation algorithm that considers:

- Available budget
- Available time
- Traveler preferences
- Estimated activity costs
- Estimated activity durations

Recommendations are compared against a baseline that selects activities in their original catalog order.

Evaluation metrics include:

- Preference coverage
- Total estimated cost
- Total activity duration
- Constraint feasibility

The algorithm does not transmit traveler information to an external AI service.

## Testing and Verification

Eight automated tests passed following the integration of both development branches.

Automated tests cover recommendation constraints, preference coverage, missing inputs, invalid inputs, budget boundaries and authentication screen rendering.

Manual verification included:

- Firebase account registration
- Trip creation and persistence
- Android and web synchronization
- Shared trip access
- Real-time packing list collaboration
- Viewer interface restrictions
- AI baseline comparison
- AI fallback behavior
- Android release APK installation

## Team Contributions

Liban Hassan contributed the initial Flutter project, frontend design, navigation structure, screens, data models and reusable widgets.

Maya Cockerham contributed Firebase configuration, authentication, persistent trip management, functional screen integration, collaborative editing, security rules, recommendation logic, automated testing and Android release preparation.

Both development histories were combined through a Git merge. The Firebase-connected screen implementations were retained to preserve working functionality. Additional frontend models and widgets were retained in the repository, although not all are used by the active screens.

## Development Milestones

- November 21, 2026: Repository initialization
- December 7, 2026: Initial frontend development
- December 10, 2026: Firebase integration and core application functionality
- December 11, 2026: Testing, Android release build and branch integration

## Limitations and Future Improvements

Firebase Storage and Cloud Functions were not deployed because the Firebase project required a billing upgrade.

Activity search uses a local sample catalog rather than a live external activity service.

The recommendation system uses local heuristic logic rather than a trained machine learning model.

Analytics, Remote Config, Crashlytics and Cloud Messaging initialization were verified, but complete end-to-end verification of every service was not performed.

Additional testing is needed for offline recovery, server-side permission rejection and simultaneous itinerary modifications.

Future improvements include live activity search, photo uploads, cloud-based notifications and expanded concurrency testing.

## AI Transparency

See AI_TRANSPARENCY.md for information about AI-assisted development, recommendation logic and verification.
