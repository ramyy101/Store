# Store

Flutter prototype that reads up to 100 products from [DummyJSON](https://dummyjson.com/products), filters by category and manages an in-memory cart. Quantities and totals reset on app exit. Prices are added in integer cents.

## Preview

Sample furniture catalog and simulated checkout. No payment is taken.

<img src="docs/media/01-Collection.png" width="212" alt="Collection"> <img src="docs/media/02-Bag.png" width="212" alt="Bag"> <img src="docs/media/03-Payment.png" width="212" alt="Payment"> <img src="docs/media/04-Confirmation.png" width="212" alt="Confirmation">

[Watch the demo](docs/media/Store.mp4)

Use Flutter with Dart 3.12.2 or later. Run `flutter pub get`, `flutter test` and `flutter run` on Android or iOS. The test exercises filtering, adding, removing and calculating the total with a fixed API response. The catalog requires internet access.

## Checkout

Product photos come from the catalog. Use fictional delivery details and choose the built-in test card or cash on delivery. Confirmation clears the bag locally. This demo does not collect card numbers, submit orders or process payments.
