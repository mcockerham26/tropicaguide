# AI Transparency and Ownership

## Project
TropicaGuide - Mobile Application Development Project 2

## AI Tool Used
ChatGPT

## Purpose of AI Assistance

Maya Cockerham used ChatGPT during development to assist with:

- Flutter and Dart implementation
- Firebase configuration
- Authentication integration
- Firestore database structure
- Security rules
- Collaborative trip functionality
- Recommendation algorithm development
- Debugging and troubleshooting
- Automated test development
- Git merge conflict resolution
- Technical documentation

## Human Verification

AI-assisted implementation was reviewed through application execution, Firebase console verification, Android emulator testing, Chrome testing, automated tests and Git version control.

AI-generated suggestions were not assumed to be correct without verification.

## Development Decisions

Accepted approaches included Firebase Authentication, nested Firestore collections, role-based permissions, deterministic packing item identifiers and local constraint-based activity recommendations.

The existing frontend was retained where compatible with functional requirements.

Replacing the working Firebase-connected screens with frontend-only implementations was rejected during branch integration.

Paid Firebase services were not enabled because the project was maintained on the free Spark plan.

## Featured AI Algorithm

The in-app recommendation system uses a preference-weighted heuristic to prioritize activities while respecting budget and time constraints.

The baseline selects activities using their original catalog order.

The system reports estimated cost, duration, preference coverage and feasibility.

## Evaluation Example

Scenario:
- Budget: $65
- Available time: 120 minutes
- Preference: Adventure

AI recommendation:
- Snorkeling Adventure
- Estimated cost: $65
- Duration: 120 minutes
- Preference coverage: 100%

Baseline:
- Estimated cost: $0
- Duration: 120 minutes
- Preference coverage: 0%

This scenario demonstrates improved preference coverage while remaining within the specified constraints.

## Failure Handling

Missing preferences and invalid inputs trigger a local fallback recommendation strategy.

The application displays a fallback message rather than presenting incomplete inputs as a successful personalized recommendation.

## Privacy

The recommendation algorithm executes locally.

Traveler preferences and trip details are not submitted to an external generative AI service by the recommendation feature.

## Verification Results

Seven automated recommendation tests and one authentication interface test passed after branch integration.

Manual verification demonstrated baseline comparison, fallback handling and collaborative packing list synchronization.

Additional service failure and concurrency testing remains necessary.

## Ownership and Attribution

Maya Cockerham directed and tested the AI-assisted implementation.

Liban Hassan contributed frontend development, models and reusable widgets.

Both members' contributions are preserved in GitHub commit history.

This document describes Maya's known AI usage. Liban should independently disclose any AI assistance used in his contributions.

Each team member is responsible for understanding, explaining and demonstrating their own contributions.
