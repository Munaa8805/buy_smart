# BuySmart code guide

This guide explains the app's files, classes, functions and variables. Small
temporary variables inside a function are grouped in section 2.

**Contents**

1. [How the app works](#1-how-the-app-works)
2. [Words and patterns used everywhere](#2-words-and-patterns-used-everywhere)
3. [App start and navigation](#3-app-start-and-navigation)
4. [Helpers: format and validators](#4-helpers-format-and-validators)
5. [Theme](#5-theme)
6. [Models](#6-models)
7. [Data layer](#7-data-layer)
8. [ShopModel: the app's state](#8-shopmodel-the-apps-state)
9. [Shared widgets](#9-shared-widgets)
10. [Screens](#10-screens)
11. [Tests](#11-tests)
12. [Where to change common things](#12-where-to-change-common-things)

---

## 1. How the app works

The code has four layers. Each layer only talks to the one below it.

| Layer | Folder | Job |
| --- | --- | --- |
| Screens and widgets | `lib/screens`, `lib/widgets` | Draw the UI and react to taps |
| State | `lib/state` | Hold the cart, user, orders and other live data |
| Data | `lib/data` | Load and save data, sign in, take payment |
| Models | `lib/models` | Describe what a product, order or card is |

**Example: what happens when you tap "Add to Cart"**

1. `ProductDetailsScreen` calls `shop.addToCart(product, quantity)`.
2. `ShopModel` changes the cart, but never above the product's limit.
3. `ShopModel._commit()` redraws the screens and saves a copy on the phone.
4. For a signed-in shopper, `ShopModel._sync()` sends the change to the server.
   If the server refuses it, the change is taken back and a message explains why.
5. The cart badge in the header shows the new number.

**What the server keeps:** products, accounts (name, email, phone and address),
carts, favorites and orders.

**What only the phone keeps:** a guest's cart and favorites, the username,
saved cards, the address's recipient, label and delivery phone, the alerts
switch, and which card paid for an order. The API has no place for these.

**What is simulated:** payments and refunds. They always succeed and no money
moves. The delivery fee and tax are added by the app; the server's order total
only counts the products.

---

## 2. Words and patterns used everywhere

These appear in almost every file, so they are explained once here.

| Code | Meaning |
| --- | --- |
| `_name` | A leading underscore means private: only that file can use it |
| `final` | Set once, then never changed |
| `late final` | Like `final`, but the value is created the first time it is used |
| `const` | Fixed when the app is built |
| `String?` | The `?` means the value can be `null` (missing) |
| `Future<T>` | A result that arrives later; wait for it with `await` |
| `get name` | A getter: a value calculated each time you read it |
| `super.key` | Passes Flutter's widget identifier along; you can ignore it |
| `StatelessWidget` | A widget that keeps no changing data of its own |
| `StatefulWidget` | A widget with a `State` class that holds changing data |
| `createState()` | Creates that `State` class |
| `_HomeScreenState` and similar | The `State` class of `HomeScreen`. Every `StatefulWidget` has one, named the same way |
| `build(context)` | Returns the UI. Flutter calls it again whenever data changes |
| `setState(() {...})` | Changes local data and redraws the widget |
| `dispose()` | Cleans up controllers and timers when a widget closes |
| `mounted` | True while the widget is still on screen; checked after an `await` |
| `VoidCallback`, `ValueChanged<T>` | A function passed to a widget, run on a tap or a change |
| `context.watch<ShopModel>()` | Reads the state **and** redraws when it changes |
| `context.read<ShopModel>()` | Reads the state once, without redrawing later |
| `context.select(...)` | Redraws only when the chosen part changes |
| `context.go(path)` | Opens a page, replacing the current ones |
| `context.push(path)` | Opens a page on top, so Back returns here |
| `context.pushReplacement(path)` | Swaps the top page for another |
| `fromJson` / `toJson` | Read an object from saved data / turn it into saved data |
| `Semantics` | Describes the UI to screen readers |

**Money is stored in cents.** `19900` means $199.00. Whole numbers avoid the
rounding errors that decimals cause. Names ending in `Cents` follow this rule.

**Common local names in `build` methods**

| Name | Meaning |
| --- | --- |
| `shop` | The `ShopModel` |
| `muted` | The softer text colour, `AppColors.onSurfaceVariant` |
| `open()` | Opens the product's page |
| `lines` | Cart or order rows |
| `totals` | The calculated `CartTotals` |
| `visible` | The items left after filtering |
| `foreground`, `subtitleStyle`, `caption` | A colour or text style reused in that widget |
| `scaler` | The phone's text-size setting, used to make boxes tall enough |
| `onSale` | True when the product has a deal |
| `entries` | The specs as a list, so they can be shown in pairs |

**Temporary names in functions**

| Name | Where | Meaning |
| --- | --- | --- |
| `hour`, `minute` | `formatDateTime` | Parts of the time |
| `month`, `year`, `today` | `Validators.expiry` | Parts of the card date, and the date to compare with |
| `previous`, `wasGuest` | `_startSession` | The data before sign-in, and whether it belonged to a guest |
| `current`, `next` | `_addQuantity` | Quantity before and after adding |
| `index`, `position` | `saveCard` | Where the old card was, and where the new one goes |
| `highest` | `_nextOrderId` | The largest order number so far |
| `cursor`, `before` | `formatEditUpdate` | Cursor position, and how many digits are before it |

## 3. App start and navigation

### `lib/main.dart`

| Name | What it does |
| --- | --- |
| `main()` | Starts the app: opens storage, loads the state, then shows the UI. Signed-in users start on `/home`, everyone else on the splash screen `/` |
| `prefs` | The phone's small key-value storage (`SharedPreferences`) |
| `api` | The one `ApiClient`, shared so all requests use the same session |
| `shop` | The one `ShopModel` the whole app shares |

### `lib/app.dart`

**`buildRouter(shop, {initialLocation})`** creates the list of pages.

| Inside it | What it does |
| --- | --- |
| `requireAccount(context, state)` | Sends guests to `/login?from=<page>`, so they return to that page after signing in. Returns `null` when no redirect is needed |
| `tab(path, build)` | Makes a page that opens without an animation, for the bottom tabs |

| Path | Screen | Needs sign-in |
| --- | --- | --- |
| `/` | `SplashScreen` | No |
| `/login` | `LoginScreen` | No |
| `/register` | `RegisterScreen` | No |
| `/forgot-password` | `ForgotPasswordScreen` | No |
| `/new-password` | `NewPasswordScreen` | No |
| `/home` | `HomeScreen` | No |
| `/products` (`?cat=` category, `?q=` search) | `ProductsScreen` | No |
| `/favorites` | `FavoritesScreen` | No |
| `/profile` | `ProfileScreen` | No |
| `/edit-profile` | `EditProfileScreen` | Yes |
| `/product/:id` | `ProductDetailsScreen` | No |
| `/cart` | `CartScreen` | No |
| `/checkout` | `CheckoutScreen` | Yes |
| `/cards` | `VisaCardScreen` | Yes |
| `/orders` | `OrderHistoryScreen` | Yes |
| `/track/:id` | `TrackOrderScreen` | Yes |

**`BuySmartApp`** is the root widget.

| Name | What it does |
| --- | --- |
| `shop` | The state, shared with every screen through `ChangeNotifierProvider` |
| `initialLocation` | The first page to show |
| `_BuySmartAppState._router` | The router, created once so redraws don't reset navigation |
| `_messenger`, `_notices`, `_showNotice(notice)` | Show background problems from `ShopModel.notices`; an ended session opens the sign-in page |
| `build` | Sets the light status bar, the theme and the router |

## 4. Helpers: format and validators

### `lib/format.dart`

| Name | What it does | Example |
| --- | --- | --- |
| `_months` | Short month names | `Jan` … `Dec` |
| `formatMoney(cents)` | Cents to dollars, with commas | `123456` → `$1,234.56` |
| `formatMoneyShort(cents)` | Same, but drops `.00` for tight spaces | `19900` → `$199` |
| `formatDate(d)` | Date as text | `Dec 25, 2026` |
| `formatDateTime(d)` | Date and 12-hour time | `Dec 25, 2026 · 02:15 PM` |
| `countLabel(n, noun)` | Number with singular or plural word | `1 item`, `3 items` |

### `lib/validators.dart`

`Validators` checks form input. Each check returns an error message, or `null`
when the input is good.

| Function | Rule |
| --- | --- |
| `digits(value)` | Not a check: removes everything except numbers |
| `required(value, message)` | Must not be empty; `message` is the error to show |
| `email(value)` | Must look like `name@site.com` |
| `password(value)` | At least 8 characters, with a letter and a number, as the server requires |
| `username(value)` | 3 to 20 letters, numbers, dots or underscores |
| `phone(value)` | Empty, or 7 to 15 digits with the usual phone symbols |
| `deliveryPhone(value)` | The same, but can't be empty |
| `street(value)` | At least 3 characters |
| `country(value)` | Two letters, such as `US` |
| `cardNumber(value)` | Exactly 16 digits |
| `visaNumber(value)` | 16 digits, starting with 4 |
| `expiry(value, {now})` | `MM/YY`, a real month, not expired. A card works until the last day of its month. `now` lets tests choose today's date |
| `cvv(value)` | Exactly 3 digits |
| `zip(value)` | 3 to 10 letters and numbers with at least one number; single spaces or hyphens are allowed in between |

## 5. Theme

### `lib/theme/app_theme.dart`

**`AppColors`** holds every colour. A name starting with `on` is for text and
icons placed on top of the matching colour.

| Name | Used for |
| --- | --- |
| `orange`, `onOrange` | Main buttons, prices, selected items |
| `white`, `onWhite` | Second button style, titles |
| `success` | In stock, delivered, confirmed |
| `warning` | Low stock |
| `error`, `onError` | Errors and Sign Out |
| `surfaceLowest` | Bottom navigation (darkest) |
| `surface` | Page background |
| `surfaceContainer` | Cards |
| `surfaceHigh` | Input fields, chips |
| `surfaceHighest` | Disabled buttons, messages |
| `onSurface`, `onSurfaceVariant` | Normal text, softer text |
| `outline`, `outlineVariant` | Hint text, thin borders |

**`Gap`** is spacing in pixels: `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24.

**`Radii`** is corner roundness: `base` 10, `md` 12, `lg` 16, `xl` 24,
`full` 999 (a pill shape).

**`Motion`** is animation timing: `stateChange` (120 ms), `surfaceEnter`
(220 ms) and `enterCurve` (fast start, soft end).

**`AppText`** holds the text styles.

| Name | Used for |
| --- | --- |
| `_display` | Base style for headings (Alatsi font) |
| `_sans(size, line, weight, spacing)` | Builds a normal text style (Instrument Sans) |
| `_mono(size, line, weight)` | Builds a number style (Spline Sans Mono), where all digits have equal width |
| `displayMobile`, `headlineLg`, `headlineMd` | Large headings |
| `titleLg`, `titleMd` | Section and item titles |
| `bodyLg`, `bodyMd`, `bodySm` | Paragraph text |
| `labelLg`, `labelMd`, `labelSm` | Buttons, links and chips |
| `monoSm`, `monoMd`, `monoLg` | Prices, counts and IDs |

| Other | What it does |
| --- | --- |
| `TextStyleTint.tint(color)` | Shortcut to recolour a style: `AppText.bodySm.tint(AppColors.orange)` |
| `buildAppTheme()` | Builds the Flutter theme: colours, input fields, messages and bottom sheets |
| `scheme` (inside it) | Our colours mapped to Flutter's colour roles |
| `border(color, [width])` (inside it) | Makes the rounded border of input fields |

## 6. Models

### `lib/models/product.dart`

**`Deal`** is a temporary lower price.

- `priceCents`: the sale price, which is what the customer pays.
- `percentOff`: the number on the discount tag.

**`Product`**

| Name | Meaning |
| --- | --- |
| `id` | Unique code: the SKU, such as `AUD-PULSE-ANC` |
| `serverId` | The server's own id, used in requests |
| `name`, `brand`, `category` | Title, maker and group. Categories are plain text from the API |
| `listPriceCents` | Normal price |
| `stock` | Units available |
| `rating`, `reviewCount` | Score out of 5 and number of reviews |
| `overview` | Description |
| `specs` | Table of details, such as `Weight` → `254 g` |
| `deal` | The current `Deal`, or `null` |
| `images` | Web addresses of the photos, main photo first |
| `shipsToday` | Adds "Ships today" on the details page |
| `priceCents` (getter) | Price today: the deal price if there is one |
| `image` (getter) | The main photo; empty when there is none |
| `isSoldOut` (getter) | True when none are left |
| `isLowStock` (getter) | True when fewer than 5 are left |
| `stockLabel` (getter) | `Sold out`, `4 left` or `18 in stock` |
| `maxQuantity` (getter) | Most units per order: the stock, up to 10 |

### `lib/models/account.dart`

**`AppUser`**: `name`, `username`, `email`, `phone` (may be empty), `address` (as
the server has it, or `null`) and `isPro`. `copyWith(...)` makes a changed copy.

**`Address`**

| Name | Meaning |
| --- | --- |
| `recipient` | Who receives the parcel |
| `label` | Name for the address, such as `Home` |
| `street` | Street and number |
| `apartment` | Apartment, suite or unit; empty if none |
| `city`, `state`, `zip`, `country` | The rest of the address; the country has two letters |
| `phone` | Phone number for the delivery |
| `isSamePlace(other)` | Whether both are the same place, whoever receives the parcel |
| `isComplete` (getter) | Whether it has the country and phone an order needs |
| `_oldCityLine` | Splits older saved addresses, which kept those three together |
| `streetLine` (getter) | Street plus apartment |
| `cityLine` (getter) | City, state and ZIP on one line |
| `singleLine` (getter) | The whole address on one line |

**`PaymentCard`** is a saved card. The full number and CVV are never saved.

- `holder`, `last4`, `expiry`, `brand`: name, last four digits, `MM/YY`, card type.
- `label` (getter): text such as `Visa •••• 4829`.

**`AccountData`** is everything saved for one shopper or for the guest.

| Name | Meaning |
| --- | --- |
| `cart` | Product id → quantity |
| `favorites` | Product ids |
| `orders` | Newest first |
| `cards` | The first card is the default |
| `address` | Shipping address, or `null` |
| `paidWith` | Order id → label of the card used |
| `alertsEnabled` | The alerts switch in Profile |
| `list(key, parse)` (inside `fromJson`) | Reads a list of saved objects |

### `lib/models/order.dart`

**`OrderStatus`** (enum): `pending`, `confirmed`, `inTransit`, `delivered`,
`cancelled`. `label` is the text shown. The API calls `inTransit` "shipped".

**`OrderLine`** is one product in an order. The name and price are copied, so
old orders stay correct if the product changes later.

- `productId`, `name`, `quantity`.
- `unitCents`: price of one unit.
- `image`: the photo at the time of purchase.
- `totalCents` (getter): price × quantity.

**`Order`**

| Name | Meaning |
| --- | --- |
| `id` | The server's id |
| `number` (getter) | Short order number: the last 8 characters of the id |
| `status` | How far along it is |
| `placedAt`, `updatedAt` | When it was ordered, and when the status last changed |
| `lines` | The products bought |
| `totalCents` | Price of the products, without delivery and tax |
| `address` | Where it was sent |
| `canCancel` (getter) | True until it is shipped |
| `isActive` (getter) | True until it is delivered or cancelled |
| `itemCount` (getter) | Total units |

## 7. Data layer

### `lib/data/repositories.dart`

These are interfaces: lists of functions without code. To use a real server,
write new classes with the same functions and pass them in `main.dart`. The
screens don't need to change.

| Interface | Functions |
| --- | --- |
| `ProductRepository` | `fetchProducts()` gets the catalog |
| `AuthRepository` | `currentUser()`, `signIn(...)`, `register(...)`, `fetchUser()`, `updateUser(user)`, `sendPasswordReset(email)`, `resetPassword(code, password)`, `signOut()`; `onSessionExpired` runs when the server ends the session |
| `ShopRepository` | `fetchCart()`, `setCartQuantity(product, quantity, before)`, `fetchFavorites()`, `setFavorite(product, saved)`, `fetchOrders()`, `placeOrder(address)`, `cancelOrder(id)` |
| `AccountRepository` | `load(email)` and `save(email, data)`; a `null` email means the guest |
| `PaymentGateway` | `charge(cents, card)` and `refund(orderId)` finish on success and throw an error on failure |

- `EmailNotVerifiedException`: thrown by `register` when the email must be
  confirmed before signing in.
- `ServerCart`: the server's `quantities` and `subtotalCents`.

### `lib/data/api_client.dart`

**`ApiClient`** sends every request. After signing in, the API gives two keys:
an access token, sent with each request and valid for 15 minutes, and a refresh
token that gets a new pair and works only once. Both are kept in the phone's
encrypted storage.

| Name | What it does |
| --- | --- |
| `_baseUrl`, `_timeout` | The API's address and the longest wait |
| `_tokens`, `_session` | The current keys, and a number that changes at each sign-in and sign-out |
| `restoreSession()`, `startSession(data)`, `endSession()` | Read, save and forget the keys |
| `send(method, path, ...)` | Sends a request. If the access token has expired, it gets a new one and tries again |
| `getAll(path)` | Gets every page of a list |
| `_request(...)`, `_decode(response)` | Send one request; read the answer or throw `ApiException` |
| `_refresh()`, `_refreshing` | Gets new keys, once for all waiting requests |
| `_saveTokens(data)` | Writes the keys to encrypted storage |
| `onSessionExpired` | Runs when the server no longer accepts the session |

`ApiException` holds the `status` and the server's `message`.
`SessionEndedException` is thrown when the shopper was signed out meanwhile.
`errorMessage(error, fallback)` picks the text to show for an error.

### `lib/data/api_product_repository.dart`

| Name | What it does |
| --- | --- |
| `ApiProductRepository` | Gets the products from the REST API |
| `productFromApi(json)` | Turns one API product into a `Product` |
| `centsFromApi(dollars)` | `79.99` → `7999` |
| `smallerImage(url)` | Asks Cloudinary for a compressed photo |

### `lib/data/api_auth_repository.dart`

**`ApiAuthRepository`** signs in through the API. The API has no username, so
that stays on the phone.

| Name | What it does |
| --- | --- |
| `_userKey`, `_extrasKey(email)` | Storage keys for the signed-in user and for the username |
| `_startSession(answer)` | Saves the keys and the user after signing in |
| `_userIn(answer)`, `_saveUser(json)`, `_saveUsername(...)` | Read and save the user; save the username |
| `profileAddressToApi(address)`, `profileAddressFromApi(json, recipient)` | Convert the account's address |
| `_clean(email)` | Removes spaces and capitals |
| `_displayName(handle)`, `_username(name, email)` | `alex_mercer` → `Alex Mercer`, and back |
| `resetToken(text)` | Finds the reset code in a pasted link or code |

### `lib/data/api_shop_repository.dart`

**`ApiShopRepository`** reads and changes the cart, favorites and orders.

| Name | What it does |
| --- | --- |
| `_cart(answer)`, `_order(answer)` | Read the cart or order in an answer |
| `orderFromApi(json)` | Turns one API order into an `Order` |
| `addressToApi(address)`, `addressFromApi(json)` | Convert addresses. The API has no state, so it is written behind the city |

### `lib/data/local_repositories.dart`

**`LocalAccountRepository`** keeps each account's data on the phone. For
signed-in shoppers, the cart, favorites and orders are only a copy, shown until
the server answers. `_key(email)` is `account:<email>` or `account:guest`.

**`SimulatedPaymentGateway`**: `charge(...)` and `refund(...)` wait for `delay`
(0.9 seconds), then succeed.

## 8. ShopModel: the app's state

### `lib/state/shop_model.dart`

**`CartLine`** is one cart row: `product`, `quantity`, and `totalCents`
(price × quantity).

**`CartTotals`** calculates the bill.

| Name | Meaning |
| --- | --- |
| `CartTotals.of(lines)` | Calculates the totals for these rows |
| `deliveryCents` | Flat delivery fee: 1200 ($12.00) |
| `taxPercent` | Tax: 8% of the subtotal |
| `subtotal`, `delivery`, `tax` | Each part, in cents. Delivery is 0 for an empty cart |
| `total` (getter) | All three added together |

**`ShopModel`** holds all live data. It extends `ChangeNotifier`, so it can tell
screens to redraw.

*Variables*

| Name | Meaning |
| --- | --- |
| `_catalog`, `_auth`, `_shop`, `_accounts`, `_payments` | The data-layer objects it uses |
| `products`, `catalogStatus` | The full catalog, and whether it is `loading`, `ready` or `failed` |
| `_user` | Signed-in user, or `null` for a guest |
| `_data` | The current shopper's `AccountData` |
| `notices` | Problems in the background, as `ShopNotice` (`message`, `sessionExpired`) |

*Loading and catalog*

| Name | What it does |
| --- | --- |
| `ShopModel.load(...)` | Loads the user and saved data, then creates the model |
| `loadCatalog()` | Downloads the products; call it again after a failure |
| `_refreshCatalog()` | Gets new prices and stock without the loading page |
| `categories` (getter) | Every category that has products, A to Z |
| `deals`, `topRated` (getters) | Products that can be bought: biggest discount first, and best rated first |
| `productById(id)` | Finds a product, or returns `null` |

*Session*

| Name | What it does |
| --- | --- |
| `user`, `isSignedIn` (getters) | Current user; whether someone is signed in |
| `signIn(email, password)` | Signs in and loads that account |
| `register(username, email, password)` | Creates an account and signs in |
| `_startSession(user)` | Switches to the user's data and gets the newest from the server |
| `_useData(user, data)` | Shows another shopper's data |
| `sendPasswordReset(email)`, `resetPassword(code, password)` | The two steps of a password reset |
| `updateProfile(user, {address})` | Saves the name, username, phone and address |
| `signOut()` | Returns to the guest |
| `_sessionExpired()` | Signs out because the server ended the session |

*Server*

| Name | What it does |
| --- | --- |
| `refreshAccount()` | Gets the account details, cart, favorites and orders |
| `_useProfile(user)` | Takes over the server's phone and address, keeping the recipient while the address is the same |
| `_fetchAccount()` | Downloads those four at the same time |
| `_mergeGuest()` | Moves a guest's cart and favorites into the account, once the account and products have loaded (`_accountLoaded`, `_merging`) |
| `_changedCart`, `_changedFavorites` | Products whose change still has to be sent |
| `_serverCart`, `_serverFavorites` | What the server had last, to go back to after a refused change |
| `_edits` | Counts changes, so an old answer never replaces a newer change |
| `_sync()`, `_sendChanges()`, `_syncing` | Send the changes one at a time; quick taps are sent as one |
| `_useServerCart(cart)`, `_rememberServer()` | Take over the server's cart; note what the server has |
| `_report(error, fallback)` | Sends a message to `notices` |

*Cart*

| Name | What it does |
| --- | --- |
| `cartLines` (getter) | Cart rows with their products |
| `cartCount` (getter) | Total units, shown on the badge |
| `addToCart(product, [quantity])` | Adds units and returns how many fitted under the limit |
| `_addQuantity(id, quantity)` | Does the adding, without saving |
| `setQuantity(product, quantity)` | Sets an exact number; 0 removes the product |

*Favorites and profile*

| Name | What it does |
| --- | --- |
| `favorites` (getter) | Favorite products |
| `isFavorite(product)` | Whether it is a favorite |
| `toggleFavorite(product)` | Adds or removes it; returns true if it is now a favorite |
| `address` (getter), `saveAddress(address)` | Read the address; save it on the server |
| `alertsEnabled` (getter), `setAlertsEnabled(enabled)` | Read and save the alerts switch |

*Cards*

| Name | What it does |
| --- | --- |
| `cards` (getter) | Saved cards, as a read-only list |
| `defaultCard` (getter) | The first card, or `null` |
| `saveCard(card, {makeDefault, replacing})` | Saves a card. `makeDefault` puts it first. `replacing` is the old card being updated. Two cards with the same last four digits count as the same card |

*Orders*

| Name | What it does |
| --- | --- |
| `orders` (getter) | All orders, newest first |
| `orderById(id)` | Finds an order, or returns `null` |
| `countOrders(status)` | How many orders have this status |
| `paidWith(order)` | Label of the card used, or `null` if it was paid on another phone |
| `placeOrder(card)` | Places the order on the server, takes payment and empties the cart |
| `_prepareServerCart(lines, subtotal)` | Checks that the server will order exactly what is on screen. Otherwise it throws `CartChangedException` |
| `cancelOrder(order)` | Cancels and refunds an order that hasn't been shipped |
| `buyAgain(order)` | Puts an old order's products back in the cart; returns how many fitted |
| `_save()` | Redraws the screens and saves on the phone |
| `_commit()` | `_save()`, and sends the change to the server |

`OrderUnconfirmedException` means the connection broke while ordering, so the
shopper should check Order History before trying again.

## 9. Shared widgets

Variables such as `label`, `title`, `icon`, `onPressed`, `onTap` and `child`
mean what they say: the text, the picture, the tap action and the content.
Only the less obvious ones are explained.

### `lib/widgets/shop_page.dart`

| Name | What it is |
| --- | --- |
| `ShopTab` | The four bottom tabs, each with `label`, `path` and `icon` |
| `ShopPage` | The frame of most pages: `header`, scrolling content and bottom navigation |
| `ShopPage.column(...)` | The same frame for a simple list of `children` |
| `slivers` | The scrolling parts of the page |
| `tab` | The highlighted tab, or `null` |
| `_HeaderFrame` | Spacing and bottom line shared by both headers |
| `BrandHeader` | Header with the logo, sign-in button (guests only) and cart badge. Uses `signedIn` and `count` |
| `TitleHeader` | Header with a back button, a title and an optional `trailing` widget |
| `fallback` | Where Back goes when there is no earlier page |
| `goBack(context, fallback)` | Goes back, or opens `fallback` |
| `BrandLogo` | The bolt icon and "BuySmart"; `size` is the icon's size |
| `_BottomNavigation` | The bottom bar; `active` is the current tab and `_item(...)` draws one tab |

### `lib/widgets/buttons.dart`

| Name | What it is |
| --- | --- |
| `PillButton` | Large main button. `leading` and `trailing` are icons, `white` and `tonal` change the colours, `busy` shows a spinner and blocks taps |
| `SmallPillStyle` | Colours for the small button: `orange`, `white`, `tonal`, `outlined`, `quiet` |
| `SmallPill` | Small button used inside cards; greyed out when `onPressed` is `null` |
| `CircleIconButton` | Round icon button. `filled` fills the icon, `bordered` adds an outline, `size` is its width |
| `TextLink` | Orange text you can tap |
| `FilterPill` | Filter chip; `selected` colours it with `selectedColor` |
| `QuantityStepper` | The − 1 + control. `min` and `max` are the limits and `onChanged` gives the new number. `height` is its size |
| `button(...)` (inside it) | Draws the − or + button |
| `BrandSwitch` | On/off switch; `value` is its position |

### `lib/widgets/common.dart`

| Name | What it is |
| --- | --- |
| `SurfaceCard` | The rounded box used everywhere. `padding`, `radius`, `color` and `border` set its look; `onTap` makes it tappable |
| `ProductImage` | A photo from the web or built into the app. Shows an icon when it can't be loaded |
| `ProductThumb` | Square product photo with rounded corners; `source` is its address |
| `StockText` | Stock text in green, yellow or red; `suffix` adds words at the end |
| `RatingText` | Star and score; empty before the first review |
| `PriceText` | Price, with the old price crossed out during a deal. `short` drops `.00` |
| `InfoChip` | Small outlined label; `mono` uses the number font, `color` and `borderColor` set its colours |
| `InfoChip.status(status)` | The same, coloured by order status |
| `SolidTag` | Small filled label, such as `NEW` or `-20%` |
| `SectionHeader` | Section title with an optional `badge` and `action` link |
| `AmountRow` | Label on the left, `amount` on the right; `labelStyle` and `amountStyle` change the text styles |
| `TotalsBreakdown` | Subtotal, delivery, tax and total. `compact` makes it smaller; `deliveryLabel` renames the delivery row |
| `row(...)` (inside it) | Draws one line of the bill |
| `HairLine` | Thin divider; `space` is the gap above and below |
| `OrderLineTile` | One product row in an order; `each` is the unit price, shown when there is more than one |
| `EmptyState` | Message for empty pages, with an optional button |
| `UserAvatar` | Round profile photo, or the first letter of the name |
| `SuccessBanner` | Green "saved" box with an optional `title` |
| `scrollIntoView(target)` | Scrolls to the widget with that key |
| `showMessage(context, message, {action})` | Shows a message at the bottom for 3 seconds |
| `messageBar(message, {action})` | The bar used for those messages |

### `lib/widgets/forms.dart`

**`LabeledField`** is a text input with a label above it.

| Name | Meaning |
| --- | --- |
| `controller` | Holds the typed text |
| `hint` | Example text shown while empty |
| `iconColor` | Colour of the icon at the left side |
| `suffix` | Widget at the right side of the input |
| `labelAction` | Link beside the label, such as "Forgot password?" |
| `validator` | The check from `Validators` |
| `keyboardType` | Which keyboard opens |
| `autofillHints` | Lets the phone suggest saved details |
| `formatters` | Rules that clean the text while typing |
| `textInputAction` | The keyboard's action button (Next or Done) |
| `capitalization` | Automatic capital letters |
| `obscure` | Hides the text |
| `mono` | Uses the number font |
| `readOnly` | Shows the text without letting it be changed |
| `onSubmitted` | Runs when Done is pressed |

**`PasswordField`** is a password input with a show/hide button. It never uses the
`newPassword` autofill hint, because the iPhone's strong password panel then
covers the keyboard and typed letters are lost.
`_PasswordFieldState._visible` stores whether the text is shown. `label`, `icon`
and `validator` can be replaced, as the "Confirm Password" field does.

**`_GroupedDigitsFormatter`** keeps only digits and adds separators while typing.

- `maxDigits`, `group`, `separator`: for a card number these are 16, 4 and a space.
- `formatEditUpdate(oldValue, newValue)`: runs on each key press and keeps the
  cursor in the right place. Its inner `join(value)` adds the separators.

**`CardFormatters`** has ready-made typing rules:

- `number`: `4532 0000 0000 4829`
- `expiry`: `09/28`
- `cvv`: up to 3 digits
- `zip`: letters, numbers, spaces and hyphens, up to 10, in capitals
- `country`: two letters, in capitals
- `_digits(max)`: helper that allows only `max` digits

**Address editor**

| Name | What it does |
| --- | --- |
| `AddressControllers` | The typed text of an address form. `isEmpty` ignores the label and country; `toAddress(recipient, phone)` builds the address |
| `AddressFields` | The address inputs, shared by the sheet and Edit Profile. `optional` allows leaving everything empty; `_check(...)` applies that rule |
| `editAddress(context, shop)` | Opens the address sheet from checkout |
| `_AddressSheet` | The sheet. `initial` is the current address; `defaultRecipient` and `defaultPhone` fill in the name and phone the first time |
| `_form` | Key used to check all fields together |
| `_recipient`, `_phone`, `_address` | Typed name, phone and address |
| `_save()` | Checks the fields, saves with `onSave`, then closes the sheet. `_busy` prevents double taps and `_error` shows why it failed |

### Other widget files

| File | Name | What it is |
| --- | --- | --- |
| `product_card.dart` | `ProductCard` | Product box with photo, tag, stock, rating and price |
| | `detailsHeight(context)` | Height of the text area; grows with the phone's text size |
| | `_BuyPill` | The small "Buy" button, which opens the product |
| | `ProductGrid` | Grid of cards. `columns` is 2 on phones and up to 5 on wide screens; `cell` is the width of one card |
| `catalog_gate.dart` | `CatalogGate` | Shows progress or "Try Again" until the products are loaded; wraps pages in `app.dart` |
| `search_field.dart` | `SearchField` | Search box. `onChanged` runs while typing and `onSubmitted` on search |
| `fill_page.dart` | `FillPage` | Page without navigation: `top`, `middle` and `bottom` parts |
| `auth_scaffold.dart` | `AuthScaffold` | Shared layout for sign-in, register and the password pages |
| | `eyebrow`, `subtitle` | Small text above and below the title |
| | `fields` | The form's inputs and button |
| | `notice` | Replaces the heading and form after sending |
| | `switchPrompt`, `switchLabel`, `onSwitch` | "New to BuySmart? Create Account" line |
| | `footer` | Content at the bottom; a security note when `null` |
| | `AuthNotice` | Round icon, message and next step, used as the `notice` |
| | `returnToLogin(context, from)` | Goes back to the sign-in page, or opens it |
| | `authPath(path, from)` | Builds the link and keeps the page to return to |
| | `finishAuth(context, from)` | After signing in, opens `from` or Home |

## 10. Screens

All screens are in `lib/screens`.

### `splash_screen.dart`

The welcome page: three slides to swipe or step through. Designs are in
`design/splash`, `design/splash_2` and `design/splash_3`.

| Name | Meaning |
| --- | --- |
| `_current` | The slide showing now, counting from 0 |
| `_goTo(index)` | Moves to a slide |
| `_browse()` | Opens Home without signing in (Skip and the last arrow) |
| `_GearSlide`, `_CompareSlide`, `_TrackSlide` | The three slides |
| `_Slide` | Fills the space, and scrolls when the content doesn't fit |
| `_Headline` | Heading that ends in orange words |
| `_PhotoCard` | Framed product photo that can be tilted |
| `_ArrowButton`, `_StepDot` | The orange arrow and the progress dots |

### `login_screen.dart` and `register_screen.dart`

| Name | Meaning |
| --- | --- |
| `LoginScreen`, `RegisterScreen` | The two pages |
| `from` | Page to open afterwards |
| `_form` | Key used to check all fields together |
| `_email`, `_password`, `_username` | Typed text (`_username` only on register) |
| `_busy` | True while waiting; prevents double taps |
| `_submit()` | Checks the form, signs in or registers, then calls `finishAuth` |
| `signIn()` (register only) | Goes to the sign-in page |
| `_confirmEmail` (register only) | True when the email must be confirmed before signing in |

### `forgot_password_screen.dart` and `new_password_screen.dart`

| Name | Meaning |
| --- | --- |
| `ForgotPasswordScreen` | Asks for an email, then shows "Check Your Inbox" |
| `_sentTo` | Email the link was sent to; `null` before sending |
| `NewPasswordScreen` | Changes the password, then shows "Password Updated" |
| `_code` | Link or code pasted from the reset email |
| `_password`, `_confirm` | The new password, typed twice |
| `_done` | True once the password was changed |
| `_busy`, `_submit()` | As on the sign-in page |

### `home_screen.dart`

| Name | Meaning |
| --- | --- |
| `_categoryIcons` | Icon for each category |
| `HomeScreen` | The Home tab |
| `_search` | Text in the search box |
| `_openProducts([query])` | Opens Products, with a search or category if given |
| `deals`, `featured`, `fresh` | Products for the carousel, "Featured" and "Special" |
| `inset`, `box(...)`, `gap(...)` | Side padding, a padded section, an empty space |
| `_DealCarousel` | Swipeable deals. `_controller` moves the pages and `_page` is the current one, used for the dots |
| `_DealBanner` | One deal; `primary` gives the first one an orange button |

### `products_screen.dart`

| Name | Meaning |
| --- | --- |
| `ProductsScreen` | The Products tab |
| `category`, `query` | Starting filters from the link |
| `_search`, `_category` | Current filters; a `null` category means All |
| `didUpdateWidget(old)` | Updates the filters when a new link opens this page |
| `_clear()` | Removes all filters |

### `product_details_screen.dart`

| Name | Meaning |
| --- | --- |
| `ProductDetailsScreen` | One product's page, found by `productId` |
| `_image` | Which photo is showing |
| `_quantity` | How many to add |
| `_toggleFavorite(shop, product)` | Saves or removes the favorite and shows a message |
| `_addToCart(shop, product)` | Adds to the cart and says if the limit was reached |
| `_Gallery` | Large photo and small photos; `images`, `selected`, `productName`, `onSelected` |
| `_Specifications` | Two-column table of `specs`; `cell(spec)` draws one item |

### `favorites_screen.dart`

- `FavoritesScreen`: the Favorites tab.
- `_FavoriteTile`: one favorite, with Remove (and Undo) and Add to Cart.

### `cart_screen.dart`

- `CartScreen`: the cart rows and bill. "Place Order" opens checkout.
- `_CartTile`: one row, for `line`. `_change(context, quantity)` updates the
  number and offers Undo when the product is removed.

### `checkout_screen.dart`

| Name | Meaning |
| --- | --- |
| `CheckoutScreen` | Address, payment and order details |
| `_form`, `_number`, `_expiry`, `_cvc` | The new-card form and its text |
| `_selected` | Chosen saved card; `null` means "Use Another Card" |
| `_paying` | True during payment; blocks Back and double taps |
| `_confirmed` | The finished order, its card and the amount paid; when set, the confirmation is shown |
| `_pay(shop)` | Checks the address and card, then places the order. A card typed here is used once and not saved |
| `_checkout(shop, lines)` | Builds the page's main content |
| `_newCardFields()` | Builds the new-card form |
| `_PaymentOption` | One payment choice; `monoSubtitle` uses the number font |
| `_Confirmation` | The "Order Confirmed" card |

### `profile_screen.dart`

| Name | Meaning |
| --- | --- |
| `ProfileScreen` | The Profile tab |
| `_guest(context)` | Content for guests |
| `_account(context, shop, user)` | Content for signed-in users; `active` and `delivered` are order counts |
| `_helpRow(context)` | The Help & Support row |
| `_UserCard` | Photo, name and email, with a pencil that opens Edit Profile |
| `_MenuCard` | Box holding menu `rows` |
| `_MenuRow` | One row. `iconColor` and `titleColor` set colours; `trailing` replaces the arrow |
| `_HelpSheet` | Help questions; `_answers` holds the questions and answers |

### `edit_profile_screen.dart`

| Name | Meaning |
| --- | --- |
| `EditProfileScreen` | Form for account details and the shipping address |
| `_user` | The details before editing |
| `_name`, `_username`, `_email`, `_phone`, `_address` | Typed text |
| `_saved`, `_banner` | Whether the "Profile Updated" banner shows, and the key used to scroll to it |
| `_save()` | Checks the form and saves. If a field is wrong, it scrolls to the first one |
| `_personalFields()` | Builds the account fields |
| `_Preview` | Photo, name and username, updated while you type |

A shopper without an address can leave that part empty. The email can't be
changed, because the API doesn't support it.

### `visa_card_screen.dart`

| Name | Meaning |
| --- | --- |
| `VisaCardScreen` | Saved cards, and the form to register or update one |
| `_form`, `_holder`, `_number`, `_expiry`, `_cvv`, `_zip` | The form and its text. The ZIP is checked but not saved |
| `_editing` | The card being updated; `null` when adding a new one |
| `_makeDefault` | The "Set as Default Card" switch |
| `_saved` | Success message, or `null` |
| `_setMode(card)` | Switches between adding (`null`) and updating a card, and refills the form |
| `_edit(card)` | Opens a card in the form and scrolls to `_formCard` |
| `_save()` | Checks the form, saves the card and shows the message |
| `_fields(editing)` | Builds the form |
| `_SavedCards` | The card list; `onSelected` runs on a tap and `_tile(...)` draws one card, with `_DefaultPill` on the default one |
| `_ModeTabs` | The Register / Update tabs. `updateLabel`, `updating`, `onRegister`, `onUpdate` control them and `tab(...)` draws one |
| `_CardPreview` | The card picture, updated while you type. `badge` says New or Saved |

### `order_history_screen.dart`

- `OrderHistoryScreen`: the orders list. `_filter` is the chosen status, and
  `null` means All. Filters other than In Transit and Delivered appear once
  they have orders. Opening the page gets the newest statuses.
- `_OrderCard`: one order. `_buyAgain(context)` refills the cart and opens it;
  `_cancel(context)` opens the confirmation. Delivered orders have "Buy Again";
  the others have "Track Order", and "Cancel Order" until they are shipped.
- `_CancelSheet`: asks before cancelling. `_confirm()` cancels the order, and
  `_busy` keeps the sheet open meanwhile.

### `track_order_screen.dart`

| Name | Meaning |
| --- | --- |
| `TrackOrderScreen` | Tracking for `orderId` |
| `_Summary` | Status, progress bar and order number; `paidWith` is the card |
| `_path` | The steps of an order that isn't cancelled |
| `stage` | How many parts are complete |
| `_copied` | True briefly after copying, to show "Copied" |
| `_reset` | Timer that changes the button back after 1.8 seconds |
| `_copy()` | Copies the full order number |
| `_Timeline` | List of delivery steps, newest first; `_describe(status)` gives each its icon and text |
| `_StepStyle` | Look of a step: `pending`, `current`, `done`, `confirmed` |
| `_TimelineStep` | One step. `isLast` hides the connecting line, `highlightTime` colours the time orange |

## 11. Tests

Run them with `flutter test`.

| File | What it does |
| --- | --- |
| `test/flutter_test_config.dart` | `testExecutable(testMain)` loads the real fonts first, so layout tests match the real app |
| `test/fake_server.dart` | `FakeServer`, an in-memory copy of the API with a demo account. It can go `offline` or refuse requests |
| `test/helpers.dart` | `newShop()` makes a new phone and server; `reload()` loads the shop again, like restarting the app |
| `test/sample_products.dart` | The products used in tests, and `FakeProductRepository`, which can also fail |
| `test/api_product_repository_test.dart` | Tests reading the API, without the internet |
| `test/shop_model_test.dart` | Tests the rules: totals, limits, saving, accounts, cards, formats and validators |
| `test/app_test.dart` | Opens pages and taps through them like a user |

Helpers in `app_test.dart`: `_pages` lists the pages to check, `_signedIn()`
makes a shop with the demo user, `_open(...)` shows a page at a chosen screen
and text size, and `_tap(...)` scrolls to something and taps it.

## 12. Where to change common things

| To change | Go to |
| --- | --- |
| Products, prices or stock | The products API; `lib/data/api_product_repository.dart` reads it |
| A product photo | The products API. `assets/images` holds the welcome photos |
| Delivery fee or tax | `deliveryCents` and `taxPercent` in `lib/state/shop_model.dart` |
| Most units per order | `maxQuantity` in `lib/models/product.dart` |
| Colours, spacing or fonts | `lib/theme/app_theme.dart` |
| Form rules and error messages | `lib/validators.dart` |
| Add a page | A new file in `lib/screens`, then a route in `lib/app.dart` |
| The server's address | `_baseUrl` in `lib/data/api_client.dart` |
| Connect real payments | A new `PaymentGateway`, used in `lib/main.dart` |
