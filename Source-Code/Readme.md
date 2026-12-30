# PaintPicker (Flutter source)

PaintPicker is a simple home management app for visualising wall paint colours.

## Features

- **Explore**: 26 curated wall colours grouped by family (Neutrals, Warm, Cool,
  Earthy, Bold), search by name/hex, favourites, and a custom colour mixer
  (hue/saturation/brightness sliders, hex input, paint finish).
- **Wall Preview**: illustrated rooms (Living Room, Bedroom, Kitchen, Home
  Office, Kids Room, Hallway) repainted live with the selected colour; daylight,
  evening and night lighting; optional wall moulding; side-by-side comparison
  with the room's saved colour.
- **My Home**: assign colours to rooms, view your home palette, favourites and
  custom mixes. Everything is saved locally on the device with
  `shared_preferences`.

## Run

```powershell
flutter pub get
flutter run
```

## Test

```powershell
flutter analyze
flutter test
```

## Build an Android APK

```powershell
flutter build apk --release
```
