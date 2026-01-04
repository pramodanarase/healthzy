# Healthzy - Flutter Hello World App

A simple Flutter application that displays "Hello World" and can run on both iOS and Android platforms.

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Flutter SDK** (latest stable version)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **For Android Development:**
   - Android Studio or Android SDK
   - Android SDK Platform 34 or higher
   - Android SDK Build-Tools

3. **For iOS Development (macOS only):**
   - Xcode (latest version from App Store)
   - CocoaPods: `sudo gem install cocoapods`
   - Xcode Command Line Tools: `xcode-select --install`

## Getting Started

1. **Clone or navigate to the project directory:**
   ```bash
   cd healthzy
   ```

2. **Get Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify your setup:**
   ```bash
   flutter doctor
   ```

## Running the App

### Run on Android

1. **Connect an Android device** or start an Android emulator
2. **List available devices:**
   ```bash
   flutter devices
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
   Or specify Android explicitly:
   ```bash
   flutter run -d android
   ```

### Run on iOS (macOS only)

1. **Open iOS Simulator** or connect an iOS device
2. **List available devices:**
   ```bash
   flutter devices
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
   Or specify iOS explicitly:
   ```bash
   flutter run -d ios
   ```

### Build for Release

**Android APK:**
```bash
flutter build apk
```

**Android App Bundle:**
```bash
flutter build appbundle
```

**iOS:**
```bash
flutter build ios
```

## Project Structure

```
healthzy/
├── lib/
│   └── main.dart          # Main application entry point
├── android/                # Android platform-specific files
├── ios/                    # iOS platform-specific files
├── pubspec.yaml           # Flutter project dependencies
└── README.md              # This file
```

## Features

- Simple "Hello World" greeting
- Material Design 3 UI
- Cross-platform support (iOS & Android)
- Modern Flutter architecture

## Troubleshooting

### Common Issues

1. **Flutter doctor shows issues:**
   - Run `flutter doctor -v` for detailed information
   - Follow the suggested fixes

2. **Android build fails:**
   - Ensure Android SDK is properly installed
   - Check that `ANDROID_HOME` environment variable is set
   - Run `flutter clean` and try again

3. **iOS build fails:**
   - Ensure Xcode is properly installed and configured
   - Run `pod install` in the `ios/` directory
   - Open the project in Xcode and check for signing issues

4. **Dependencies issues:**
   ```bash
   flutter clean
   flutter pub get
   ```

## Next Steps

- Customize the UI in `lib/main.dart`
- Add more screens and navigation
- Integrate with APIs or databases
- Add state management (Provider, Riverpod, Bloc, etc.)
- Add tests

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

## License

This is a sample project for demonstration purposes.


