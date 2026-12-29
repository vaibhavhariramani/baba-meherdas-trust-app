# Baba Meherdas Trust

The Android app of Shri Saint Baba Meherdas Trust, Murlipura, Jaipur. It works offline, in Hindi and English.

## Features

- Daily temple programme, with what comes next in Jaipur time
- Photos of the temple, satsang and kalash yatra, with zoom
- Jap counter for a 108-bead mala, which remembers your count
- About the trust, the temple and its service
- Call, WhatsApp, directions and social pages

## Screenshots

<img src="docs/screenshots/home.png" width="220" alt="Home page in Hindi"> <img src="docs/screenshots/photos.png" width="220" alt="Photos"> <img src="docs/screenshots/jap.png" width="220" alt="Jap counter"> <img src="docs/screenshots/contact.png" width="220" alt="Contact page">

## Built with

Flutter 3.47, Dart 3. Android 7.0 (API 24) or newer, targeting Android 16 (API 36).

## Run it

```sh
flutter pub get
flutter run
```

Run the checks with `flutter analyze` and `flutter test`.

## Changing the content

All text, timings, contact details and photo captions are in `lib/content.dart`. Photos are in `assets/photos`.

## Release build

Create `android/key.properties` (it is git-ignored) with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` for your upload key, then run:

```sh
flutter build appbundle --release
```

## Older version

The first version (2020) showed the trust's website inside the app. It comes from [ShriBabaMeherdasJaipur/Mandir-App](https://github.com/ShriBabaMeherdasJaipur/Mandir-App) and is in the git history, without its Firebase settings file and APKs.

## Privacy

See [PRIVACY.md](PRIVACY.md).

## Author

Made by Vaibhav Hariramani. [Portfolio](https://vaibhavhariramani.github.io/) · [LinkedIn](https://www.linkedin.com/in/vaibhav-hariramani-087488186/) · [GitHub](https://github.com/vaibhavhariramani)
