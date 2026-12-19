<p align="center">
  <img src="assets/branding/campuseats-lockup-white-bg.png" alt="CampusEats" width="600">
</p>

<p align="center"><strong>Your campus. Your next bite.</strong></p>
<p align="center">A simple, phone-first Flutter UI for a university cafeteria.</p>

## Firebase integration

Firebase is a confirmed course requirement. CampusEats uses Authentication and Firestore. The Firebase project is connected. Email verification and the complete live checkout still need a manual test.

Registration, verified email sign-in, session restoration and sign-out are implemented. The app connects to the CampusEats Firebase project; local emulator mode is available for testing. See [Firebase setup](docs/FIREBASE_SETUP.md) for configuration and testing. The updated [project documentation (PDF)](output/pdf/CampusEats_Project_Documentation.pdf) includes the authentication and checkout screens.

## About

CampusEats is a student project for **Professional Training in Mobile Applications (Flutter), Semester 5**. The concept helps students browse cafeteria food and plan pickup between lectures.

This version demonstrates the complete cafeteria flow: login, browse food, add to cart, select a pickup time, place a demo order, and view order history. It uses local sample data and images. Login uses Firebase Authentication. Checkout still simulates an order without sending a real cafeteria order or payment. Cart is stored in memory. Confirmed orders and the student profile are saved in Firestore.

## What's included

- **Authentication:** registration, email/password sign-in, email verification, error messages, password visibility, remembered sign-in and sign-out.
- **Home:** a purple app bar and a scrollable menu with four food items, photos, descriptions, and sample prices in EGP.
- **Details:** the selected item's image, title, description, price, and Add to cart button.
- **Cart:** quantity controls, item removal, a running total, and a cart badge counting all quantities.
- **Checkout:** select a future pickup slot within the next hour, then confirm the demo order.
- **Confirmation:** review the order and pickup time, then return to the menu or view orders.
- **Orders:** see confirmed orders, their item quantities, totals, and pickup times, newest first.
- **Profile:** see the email used at login and log out.
- **Bottom navigation:** Home, Orders, and Profile, with the cart in the app bar.
- **Branding:** CampusEats logo assets, Work Sans, and a shared theme.

The code uses basic Flutter widgets and Dart concepts from our lectures, keeping it easy for the team to read and explain.

## Run the app

### Requirements

- Flutter installed and available in your terminal.
- Dart **3.13.7 or later, below 4.0.0**, as required by `pubspec.yaml`.
- A supported device, emulator, or browser. macOS development requires Xcode.

The current project was checked with **Flutter 3.47.8 / Dart 3.13.7**. Use the same Flutter version for the most consistent team setup.

### Setup

Clone this repository using its GitHub **Code** button's URL, then open the project folder in your terminal. The Firebase client configuration is included. See [Firebase setup](docs/FIREBASE_SETUP.md) for platform requirements and emulator testing.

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
3. Create an account and verify its email before signing in. Arbitrary example credentials are not accepted by Firebase.
4. Tap the eye icon to show or hide the password.
5. After login, tap any menu item to open its details.
6. Add the same item twice: the cart badge counts two items, but the cart has one row with quantity two.
7. Open the cart, adjust quantities, and tap **Choose pickup time**.
8. Select a pickup slot and tap **Place order** to see confirmation.
9. Tap **View orders** to see the order history. The cart is now empty.
10. Switch between Home, Orders, and Profile. Profile shows your login email; logging out clears the cart and session while saved orders remain in Firestore.

Home does not navigate back to Login. Back from Details returns to Home. Cancelling checkout keeps the cart unchanged.

While `flutter run` is active, press **r** for hot reload, **R** for hot restart, or **q** to stop. After adding new assets, stop and run the app again.

## Code map

```text
lib/
├── main.dart                  # Initializes Firebase and starts AuthGate
├── auth/                      # Authentication routing and errors
├── models/
│   ├── food_item.dart         # One menu item
│   ├── cart_item.dart         # A food item and its quantity
│   └── food_order.dart        # A completed order snapshot
├── data/
│   ├── menu_items.dart        # The four sample menu items
│   ├── app_session.dart       # Cart, totals, and orders for one session
│   └── firestore_store.dart   # Profile and order persistence
├── screens/
│   ├── login_screen.dart      # Validated Firebase sign-in
│   ├── register_screen.dart   # Account creation
│   ├── verify_email_screen.dart # Email verification
│   ├── home_screen.dart       # Session owner and bottom navigation
│   ├── menu_screen.dart       # Food list
│   ├── details_screen.dart    # Food details and Add to cart
│   ├── cart_screen.dart       # Quantity controls and total
│   ├── checkout_screen.dart   # Pickup selection and order submission
│   ├── confirmation_screen.dart
│   ├── orders_screen.dart     # Confirmed order history
│   └── profile_screen.dart    # Email and logout
├── widgets/
│   ├── cart_button.dart       # App-bar cart icon and quantity badge
│   ├── empty_state.dart       # Empty cart/order messages
│   └── order_summary.dart     # Item quantities, prices, and total
├── utils/
│   └── format_pickup.dart     # Local date and pickup time display
└── theme/
    ├── app_colors.dart        # Shared color palette
    └── app_theme.dart         # Shared styles

assets/
├── branding/                  # Logos and wordmarks
├── fonts/                     # Work Sans and its license
└── images/                    # Local food photos

test/
├── app_session_test.dart      # Quantities, totals, order snapshots
├── cart_flow_test.dart        # Full shopping flow and logout
├── widget_test.dart           # Login, navigation, and layout checks
├── firebase_auth_test.dart    # Auth routing, verification, and failures
└── firestore_store_test.dart  # Profile and order persistence
```

**Suggested reading order:** `main.dart` → the models → `app_session.dart` → `home_screen.dart` → the other screens.

### How the data works

- Home creates one `AppSession` and passes it to Details, Cart, and Checkout through constructor arguments.
- `AppSession` uses plain lists and methods. Getters calculate the cart quantity and total with simple loops.
- Screens use `setState` after cart changes. When a pushed screen closes, the caller refreshes its badge.
- Checkout copies the cart into an order before clearing it, so later cart changes cannot change an old order.
- Firestore saves each verified student’s profile and confirmed orders. The cart uses local session state and basic Flutter state management.

### Navigation

```text
Login → Home → Details → Cart → Checkout → Confirmation
         ↕                                  ↓
       Orders ←──────────────────────── View orders
         ↕
       Profile → Log out → Login
```

- `AuthGate` uses Firebase auth state to choose Login, Verification or Home. A changed account or verification state clears old routes.
- `Navigator.push` opens Details, Cart, Checkout, and Confirmation.
- `Navigator.pop` returns to the previous screen; it can also return a result.
- Checkout returns its new order through Cart (and Details, if open) to Home. Home then opens Confirmation, so Back never reopens the submitted checkout.
- Firebase sign-out makes `AuthGate` open Login and remove the old session's screens.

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
