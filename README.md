<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/branding/campuseats-lockup-white.png">
    <img src="assets/branding/campuseats-lockup-color.png" alt="CampusEats" width="400">
  </picture>
</p>

<p align="center"><strong>Your campus. Your next bite.</strong></p>
<p align="center">A simple, phone-first Flutter UI for a university cafeteria.</p>

## About

CampusEats is a student project for **Professional Training in Mobile Applications (Flutter), Semester 5**. The concept helps students browse cafeteria food and plan pickup between lectures.

This version covers our weekly UI assignments: a login form, a home menu, and an item details screen. It uses local sample data and images. Login demonstrates input validation; it does not authenticate accounts. Ordering, pickup scheduling, payments, and a backend are outside the current implementation.

## What's included

- **Login:** email and password controllers, validation, error messages, password visibility, and a success message.
- **Home:** a purple app bar and a scrollable menu with four food items, photos, descriptions, and sample prices in EGP.
- **Details:** the selected item's image, title, description, and price, with a back button.
- **Branding:** CampusEats logo assets, Work Sans, and a shared theme.

The code uses basic Flutter widgets and Dart concepts from our lectures, keeping it easy for the team to read and explain.

## Run the app

### Requirements

- Flutter installed and available in your terminal.
- Dart **3.13.7 or later, below 4.0.0**, as required by `pubspec.yaml`.
- A supported device, emulator, or browser. macOS development requires Xcode.

The current project was checked with **Flutter 3.47.8 / Dart 3.13.7**. Use the same Flutter version for the most consistent team setup.

### Setup

Clone this repository using its GitHub **Code** button's URL, then open the project folder in your terminal:

```bash
flutter pub get
flutter devices
flutter run
```

To run directly on a Mac:

```bash
flutter run -d macos
```

Resize the Mac window to a phone-like width to preview the mobile layout. Platform folders are included for Android, iOS, web, and macOS; each platform needs its own development setup.

### Try the demo

1. Submit empty fields to see the required-field messages.
2. Try an invalid email or a password shorter than six characters.
3. Enter `student@example.com` and `123456` to continue. These are example inputs, not registered credentials.
4. Tap the eye icon to show or hide the password.
5. After login, tap any menu item to open its details.
6. Use the details back arrow to return Home. Home does not return to Login.

While `flutter run` is active, press **r** for hot reload, **R** for hot restart, or **q** to stop. After adding new assets, stop and run the app again.

## Code map

```text
lib/
├── main.dart                  # Starts the app and applies the theme
├── models/
│   └── food_item.dart         # Data stored for one food item
├── data/
│   └── menu_items.dart        # The four sample menu items
├── screens/
│   ├── login_screen.dart     # Form, controllers, and validation
│   ├── home_screen.dart      # Menu built with ListView.builder
│   └── details_screen.dart   # One reusable screen for any food item
└── theme/
    ├── app_colors.dart       # Shared color palette
    └── app_theme.dart        # Text, fields, buttons, cards, and app bars

assets/
├── branding/                 # Purple and white logos and wordmarks
├── fonts/                    # Work Sans and its license
└── images/                   # Local food photos

test/
└── widget_test.dart          # Validation, layout, and navigation checks
```

**Suggested reading order:** `main.dart` → `food_item.dart` → `menu_items.dart` → the three screens → the theme.

### Navigation

```text
Login ── valid form ──> Home ── tap food ──> Details
                        ↑                    │
                        └──── back arrow ────┘
```

- `Navigator.pushReplacement` replaces Login with Home.
- `Navigator.push` opens Details above Home.
- `Navigator.pop` closes Details and returns Home.

## Working together

Start each change from an up-to-date `main` branch, then create your own branch:

```bash
git switch main
git pull
git switch -c your-change-name
```

Make a small, focused change, then check it:

```bash
dart format lib test
flutter analyze
flutter test
```

Commit the files you changed, push your branch, and open a pull request on GitHub for a teammate to review:

```bash
git status
git add <files-you-changed>
git commit -m "Describe your change"
git push -u origin your-change-name
```

Keep styles in the shared theme and sample menu content in `menu_items.dart`. Prefer basic widgets and readable code. Keep `pubspec.lock` in Git so teammates resolve the same package versions.

## Brand and asset credits

CampusEats uses purple `#AA0082`, white, dark gray `#383838`, and green `#00FFB0` as an optional accent. Breadfast inspired the color direction; this is an independent student project with its own logo.

- CampusEats logo and wordmark assets are in [`assets/branding`](assets/branding/).
- Work Sans is bundled with its [SIL Open Font License](assets/fonts/OFL.txt).
- Food photo sources are listed in [Image credits](IMAGE_CREDITS.md). Photos illustrate the sample menu, not actual cafeteria products.
