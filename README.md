# Sandwich Shop

A simple Android app for browsing sandwiches and putting together an order.

## Features

- Browse sandwiches with pictures, descriptions and prices.
- Choose a sandwich and quantity, and see its subtotal before adding it to the basket.
- Review the basket, remove items, and see the subtotal, delivery fee and total.
- Place an order, which is saved on the device. View saved orders on the Orders screen.
- Save customer details and a newsletter preference in Settings.
- Choose Small, Default or Large text for the app.

The app saves orders locally; it does not process payments.

## Run the app

The app currently supports Android only. You will need Flutter and an Android emulator installed.

From the project folder, install dependencies:

```sh
flutter pub get
```

List available emulators, then launch one:

```sh
flutter emulators
flutter emulators --launch <emulator_id>
```

With the emulator running, start the app:

```sh
flutter run
```

## Run the tests

```sh
flutter test
```

## Screenshots

### Menu
The shop has a Menu that is currently selling two sandwiches and nachos.

![Sandwich menu](assets/images/sandwich_menu.jpeg)

### Basket
The shop has a basket where items you order are added to.
![Basket](assets/images/sandwich_basket.jpeg)
