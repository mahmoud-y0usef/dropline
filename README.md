# Dropline

Delivery order tracker for a small shop or restaurant. Each order moves through Placed, Preparing, On the way and Delivered, with a courier and an ETA once it leaves.

**Live demo:** https://mahmoud-y0usef.github.io/dropline/

![Orders on desktop](screenshots/desktop-orders.png)

## What it does

- Order cards with a step timeline and the current status highlighted
- One button moves an order to the next step; sending it out asks you to pick a courier first
- Courier and a 25 minute ETA show while the order is on the way
- Cancel an open order; delivered and cancelled orders are locked
- Search by order number, customer or address, and filter by status with live counts
- Two columns on wide screens, one on a phone

![Phone](screenshots/mobile-orders.png)

## Stack

Flutter (web build), Dart. All the rules live in `lib/order.dart` (status flow, courier rule, filters, counts) and are covered by 7 unit tests in `test/order_test.dart`. Data is in memory with sample orders, there is no backend.

## Run

```bash
flutter pub get
flutter test
flutter run -d chrome
flutter build web --release --base-href /dropline/ -o docs
```

The `docs/` folder is the published GitHub Pages build (the CanvasKit runtime is loaded from Google's CDN).
