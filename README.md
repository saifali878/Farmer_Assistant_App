# 🌾 Farmer Assistant App

A Flutter-based mobile application developed to support farmers with farm management, agricultural information and AI-powered assistance using Firebase and Google Gemini AI.

## 📌 About the Project

Farmer Assistant App is designed to bring useful farming tools into one platform. It helps farmers manage farm information, track expenses, access weather information, calculate fertilizer requirements, manage reminders and get AI-powered farming assistance.

## ✨ Key Features

- **User Authentication:** Secure registration and login.
- **Farm Management:** Manage farm-related information.
- **Expense Tracking:** Record and monitor farming expenses.
- **Weather Information:** Access weather-related information.
- **Fertilizer Calculator:** Calculate fertilizer requirements.
- **Reminders:** Manage important farming activities.
- **AI Farming Assistant:** Get farming assistance using Google Gemini AI.
- **Agricultural Market:** Access agricultural market information.
- **User Profile:** Manage user account information.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Application development framework |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Firebase Storage | File storage |
| Firebase App Check | Application verification |
| Google Gemini AI | AI-powered farming assistant |

## 📥 How to Download the Project

### Method 1: Download ZIP

1. Open this repository: https://github.com/saifali878/Farmer_Assistant_App
2. Make sure the `clean-main` branch is selected.
3. Click the green **Code** button.
4. Select **Download ZIP**.
5. Extract the downloaded ZIP file on your computer.
6. Open the extracted project folder in Visual Studio Code or Android Studio.

### Method 2: Clone Using Git

Install Git first. Open Command Prompt or PowerShell and run:

```bash
git clone -b clean-main https://github.com/saifali878/Farmer_Assistant_App.git
cd Farmer_Assistant_App
```

## 💻 Requirements

Install these tools before setting up the project:

- Flutter SDK
- Android Studio
- Android SDK
- Git
- Visual Studio Code (recommended)

## ⚙️ Installation and Setup Guidelines

**Step 1: Open the project**

Open the downloaded `Farmer_Assistant_App` folder in Visual Studio Code or Android Studio.

**Step 2: Install dependencies**

Open the terminal inside the project folder and execute:

```bash
flutter pub get
```

**Step 3: Configure Firebase**

The project contains these Firebase configuration files:

- `android/app/google-services.json`
- `lib/firebase_options.dart`

Firebase configuration must be valid for the Firebase project being used. If using a different Firebase project, update the configuration files accordingly.

**Step 4: Configure Firebase App Check**

Firebase App Check must be configured for the target platform. Debug builds require their debug tokens to be registered in Firebase Console.

## ▶️ Run the Application

Connect an Android device or start an Android emulator, then use:

```bash
flutter run
```

## 📦 Build Android APK

To generate a debug APK:

```bash
flutter build apk --debug
```

The generated APK can be found at:

`build/app/outputs/flutter-apk/app-debug.apk`

## 📁 Project Structure

```text
Farmer_Assistant_App/
├── android/          # Android platform files
├── assets/           # Images and application assets
├── lib/
│   ├── models/       # Data models
│   ├── providers/    # State management
│   ├── screens/      # Application screens
│   ├── services/     # Firebase and app services
│   ├── theme/        # Application theme
│   ├── utils/        # Utility files
│   ├── widgets/      # Reusable widgets
│   ├── main.dart     # Application entry point
│   └── firebase_options.dart
├── web/              # Web platform files
├── pubspec.yaml      # Flutter dependencies
├── pubspec.lock      # Dependency lock file
└── README.md         # Project documentation
```

## 🎯 Project Objective

The main objective is to provide farmers with an easy-to-use digital assistant that combines farm management tools, agricultural information and AI-powered support in one application.

## 👨‍💻 Project Information

- **Project Name:** Farmer Assistant App
- **Framework:** Flutter
- **Language:** Dart
- **Backend:** Firebase
- **AI Integration:** Google Gemini
- **Repository Branch:** clean-main

---

**Repository:** https://github.com/saifali878/Farmer_Assistant_App
