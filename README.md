# BuySmart

Flutter shopping app built from the screens in `design/`.

    flutter run
    flutter test

Products, accounts, carts, favorites and orders come from the REST API described
at <https://countries-restapi.munaa.dev/api-docs>. Create an account in the app
to sign in. Cards and usernames stay on the phone.
Payments and refunds are simulated.

- `docs/CODE_GUIDE.md`: explains every file, class and function
- `lib/data/api_client.dart`: sends requests and keeps the session
- `lib/data/api_*_repository.dart`: products, sign-in, and cart/favorites/orders
- `lib/data/repositories.dart`: interfaces the app uses to reach its data
- `lib/state/shop_model.dart`: session, cart, favorites and orders
- `lib/theme/app_theme.dart`: tokens from the design system
- `lib/screens/`, `lib/widgets/`: UI
