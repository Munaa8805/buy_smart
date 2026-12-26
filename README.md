# BuySmart

Flutter shopping app built from the screens in `design/`.

    flutter run
    flutter test

Data is local sample data. Sign in as `alex@buysmart.app` with any password of
8 or more characters for a pre-filled account. Payments are simulated.

- `lib/data/repositories.dart`: interfaces to implement for a real backend
- `lib/state/shop_model.dart`: session, cart, favorites and orders
- `lib/theme/app_theme.dart`: tokens from the design system
- `lib/screens/`, `lib/widgets/`: UI
