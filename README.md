DiaTrack Mobile App 📱

DiaTrack Mobile App is a Flutter-based patient-facing application designed to help individuals assess their Type 2 Diabetes risk, receive personalized lifestyle recommendations, and monitor their health metrics in real time.
It connects seamlessly with the DiaTrack backend (FastAPI) to provide accurate predictions powered by an ensemble machine learning model with SHAP-based explanations.

🚀 Features

Risk Prediction – Receive your Type 2 Diabetes risk score instantly.

Personalized Recommendations – Get lifestyle and health tips tailored to your risk factors.

Health Tracking – Monitor key health metrics over time.

User-Friendly Interface – Simple, clean, and responsive design for ease of use.

Real-Time Sync – Communicates directly with the DiaTrack backend for updated insights.

🛠️ Tech Stack

Frontend: Flutter (Dart)

Backend: FastAPI (Python) — connected via REST API

State Management: Provider / Riverpod (adjust if applicable)

ML Models: CatBoost, HistGradientBoosting, TabNet (stacked ensemble with XGBoost meta-learner)

Deployment: Android, iOS (planned)

📦 Installation
Prerequisites

Make sure you have installed:

Flutter SDK

Dart SDK (comes with Flutter)

Android Studio / Xcode for device simulation

A connected DiaTrack backend instance

Steps
# Clone the repository
git clone https://github.com/Yendoh-Derek/DiaTrack-Mobile-App.git

# Navigate to the project folder
cd DiaTrack-Mobile-App

# Install dependencies
flutter pub get

# Run the app
flutter run

📁 Project Structure
DiaTrack-Mobile-App/
│
├── lib/
│   ├── core/              # API client, constants, utilities
│   ├── features/          # App features (auth, home, risk prediction, etc.)
│   ├── widgets/           # Reusable UI components
│   └── main.dart          # Entry point
│
├── assets/                # Images, icons, etc.
├── pubspec.yaml           # Flutter dependencies
└── README.md

🤝 Contributing

We welcome contributions to improve DiaTrack.

Fork the repo

Create a new branch (feature/your-feature)

Commit your changes

Push to your fork

Open a Pull Request
