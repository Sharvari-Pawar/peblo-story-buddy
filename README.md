# peblo_story_buddy

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# 📚 Peblo AI Story Buddy

An interactive, responsive, and educational Flutter application designed to enhance reading comprehension and engagement in children through dynamic storytelling, audio narration, and interactive quizzes.

---

## 🏛️ Project Details
*   **College:** Rajendra Mane College of Engineering and Technology
*   **Department:** Computer Engineering / Information Technology
*   **Academic Year:** 2026
*   **Project Type:** Mobile & Web Application Development Lab

---

## ✨ Core Features

### 1. 📚 Dynamic Multi-Story Selection
*   Features a beautifully structured Home Screen displaying available story modules.
*   Dynamically loads story contexts, questions, and options asynchronously using local JSON configuration files (`assets/`).

### 2. 🔊 Text-to-Speech (TTS) Narration
*   Integrated an audio engine using the `flutter_tts` package to narrate the story aloud.
*   Includes immediate playback controls (Play/Stop toggle) built natively into the responsive AppBar.

### 3. 🌙 Smart Theme Toggle (Light/Dark Mode)
*   Implements a real-time stateful theme provider allowing users to swap between light and dark visual aesthetics instantly.
*   Optimized dark-palette typography constraints to minimize digital eye strain during night reading.

### 4. 🖥️ Micro-Responsive Layout
*   Built with explicit layout boundaries (`BoxConstraints(maxWidth: 700)`) guaranteeing that the application retains an explicit, user-friendly mobile form factor even when simulated on large desktop web viewports (Google Chrome).

### 5. 🎊 Feedback Animations
*   **Gamified Success State:** Renders custom canvas-painted confetti simulation on registering correct quiz selections.
*   **Dynamic Failure State:** Triggers a horizontal elastic-in shake transformation vector (`Transform.translate`) via explicit `AnimationController` chains upon incorrect inputs.

---

## 🛠️ Tech Stack & Dependencies

*   **Framework:** Flutter SDK (Dart Language)
*   **State Management:** Native Stateful Architecture (`setState`)
*   **Data Format:** JSON Parsing via `dart:convert`
*   **Packages:** `flutter_tts`

---

## 📂 Architecture Mapping

```text
├── assets/
│   ├── quiz_data.json       # Structural payload for "Peblo and the Magic Tree"
│   └── lion_mouse.json      # Structural payload for "The Lion and the Mouse"
└── lib/
    └── main.dart            # Contains Core App State, Navigation Logic, and UI Framework


    dependencies:
  flutter:
    sdk: flutter
  flutter_tts: ^4.1.0

flutter:
  assets:
    - assets/quiz_data.json
    - assets/lion_mouse.json



Build Commands
Fetch dependencies via terminal:

Bash
flutter pub get
Compile and serve the application onto the Chrome instance:

Bash
flutter run -d chrome
