# StayNest — customer app

The Flutter **customer app** for StayNest, a PG (paying guest) discovery
platform. Customers sign in with Google and browse **approved, published**
PGs: rooms, bed availability, prices, amenities and house rules.
Booking comes in a later phase.

It is built on a **reusable, theme-aware widget library**. Every component
is shown live in the in-app **Component Gallery**. The original
starter-template demo (shop, chat, orders) is kept under `/demo` as a
reference.

## Getting started

```bash
flutter pub get
flutter run        # starts on Welcome → "Continue with Google" (faked for now)
flutter analyze
flutter test
```

Requirements: Flutter 3.47+ / Dart 3.

Dependencies:

| Package | Used for |
|---|---|
| `go_router` | Routing |
| `fl_chart` | Charts |
| `shared_preferences` | Saving the user's theme choice |

Everything else uses built-in Flutter widgets.

## Project structure

```text
lib/
├── main.dart                     # boots app, restores saved theme
├── app.dart                      # MaterialApp + scopes (theme, session, data)
├── shared_widgets.dart           # ← public barrel: import this one file
├── core/
│   ├── theme/                    # design tokens + theme (StayNest navy + orange)
│   ├── router/                   # routes, sign-in redirect, /demo routes
│   └── utils/                    # responsive helpers, ₹ / time formatters
├── shared/widgets/               # the widget library (AppButton, AppCard, AppLogo…)
├── features/
│   ├── session/                  # Google sign-in (SessionController) + Welcome
│   ├── discovery/                # PG models, fake discovery API, Home/Search/Detail/Saved
│   ├── alerts/                   # notification inbox + preferences
│   ├── account/                  # Account tab
│   ├── shell/                    # CustomerShell (tabs) + demo AppShell/drawer
│   └── …                         # template demo features (products, cart, chat…)
└── screens/                      # Component Gallery
```

## StayNest screens and routes

Signed-out users who open a customer route are sent to `/welcome`. After
signing in they land on Home.

| Route | Screen | Notes |
|---|---|---|
| `/welcome` | Welcome / sign in | Value carousel, Continue with Google |
| `/` | Home (tab) | Search entry, category and locality shortcuts, beds open now, recently updated |
| `/search?q=&category=` | Search (tab) | Text search, quick chips, filter sheet (type, budget, room type, amenities, open beds), sort |
| `/pg/:id` | PG details | Photos, price & deposit, live availability bar, amenities, location; Rooms tab (floors → rooms → beds) and room sheet; house rules; "Get updates" |
| `/saved` | Saved (tab) | Shortlisted PGs |
| `/account` | Account (tab) | Profile, shortcuts, appearance, help, developer tools, sign out |
| `/notifications` | Notifications | All / Unread, tap to mark read and open the PG, mark all read |
| `/notifications/preferences` | Notification settings | Per-category toggles; account & security always on; SMS / WhatsApp / email "coming soon" |
| `/settings` | Appearance | Theme mode + colour |
| `/gallery`, `/screens` | Developer tools | Component gallery, list of every route |
| `/demo/…` | Template demo | Original starter screens |

### Business rules the UI follows

These come from the product spec:

- The discovery API only returns PGs that are **APPROVED and PUBLISHED**.
  The fake repository filters out the pending sample listing in the same way.
- **Availability is derived from bed records:** `AVAILABLE`, `OCCUPIED` or
  `MAINTENANCE`. Totals are never stored separately.
- **Pricing:**
  - **Per bed:** each bed has its own rent and deposit.
  - **Per room:** the room is rented as a whole, so it only counts as
    available when every bed in it is free.
- Currency is INR, with Indian digit grouping (`₹1,25,000`).
- PG categories (men / women / co-living) are still to be confirmed by
  product.
- Notification deep links carry only a PG ID.

### Data (fake for now)

Screens read data only through these classes. Swap their method bodies for
HTTP calls and the screens don't need to change:

| Class | Real service |
|---|---|
| `DiscoveryRepository` | `pg-discovery-service` |
| `NotificationRepository` | `pg-notification-service` |
| `SessionController.signInWithGoogle` | Google sign-in → `POST /v1/auth/google` on `pg-identity-service` |

`App(...)` accepts `session`, `discoveryRepository` and
`notificationRepository`, so tests can inject fakes.

**Testing a screen directly:** `pumpAppAt(tester, '/pg/pg_1001')` in
`test/app/test_app.dart` starts the app signed in. Pass `signedIn: false` to
test the Welcome redirect. The tests in `test/app/` cover:

- `routes_test.dart`: opens every route at phone and desktop sizes.
- `staynest_flows_test.dart`: real user journeys.
- `staynest_text_scale_test.dart`: every StayNest screen at 1.5× text, light
  and dark.

## Theming

There is one source of truth for the app's look:

| File | What it holds |
|---|---|
| `core/theme/app_colors.dart` | Default seed color, seed options and semantic base colors |
| `core/theme/app_spacing.dart` | `AppSpacing`, `AppRadius`, `AppElevation`, `AppShadows`, `AppDurations` |
| `core/theme/app_text_styles.dart` | Type scale |
| `core/theme/app_semantic_colors.dart` | success / warning / info / error as a `ThemeExtension` (`AppIntent`) |
| `core/theme/app_theme.dart` | Builds the full `ThemeData` (all component themes) from a seed color |
| `core/theme/theme_controller.dart` | `ChangeNotifier` with `mode` + `seedColor`, saved through `ThemeStorage` |

Widgets **never** hard-code colors, font sizes, spacing or radii. They read the
theme like this:

```dart
context.colors.primary              // ColorScheme
context.textStyles.titleMedium      // TextTheme
context.semantic.success            // AppSemanticColors
padding: const EdgeInsets.all(AppSpacing.lg)
```

Change the theme at runtime from anywhere:

```dart
final theme = ThemeScope.read(context);
theme.setSeedColor(const Color(0xFF00897B));   // whole app recolors
theme.setMode(ThemeMode.dark);
```

Every component also accepts optional overrides (`backgroundColor`, `radius`,
`padding`, …) for one-off changes. These leave the global theme untouched.

## Usage examples

```dart
import 'package:state/shared_widgets.dart';

AppButton(label: 'Save', onPressed: save);
AppButton(label: 'Delete', variant: AppButtonVariant.destructive, isLoading: busy, onPressed: delete);
AppButton.icon(icon: Icons.share, tooltip: 'Share', onPressed: share);

const AppAlert(intent: AppIntent.warning, message: 'Your trial ends in 3 days');
AppToast.show(context, 'Saved', intent: AppIntent.success);
final ok = await showAppConfirmDialog(context, title: 'Delete?', message: 'This cannot be undone', isDestructive: true);

AppBadge.count(count: 5, child: const Icon(Icons.mail));
AppCard(variant: AppCardVariant.outlined, title: 'Order #42', onTap: open);

AppTextField(label: 'Email', isRequired: true, validator: AppValidators.email());
AppDropdown<String>(label: 'Role', items: [...], value: role, onChanged: setRole);

AppLineChart(series: [AppChartSeries.fromValues('Revenue', [3, 5, 4, 8])], filled: true);
AppPagination(currentPage: page, totalItems: 95, pageSize: 10, onPageChanged: load);

AppAdaptiveScaffold(items: navItems, selectedIndex: i, onSelected: select, body: page);
AppDataTable<User>(columns: [...], rows: users, sortable: true);
```

Each widget file has dartdoc with more examples. The gallery section files
(`lib/screens/gallery/sections/`) are full working references.

## State management

- **Local UI state** uses `setState`. Examples: quantity selector, search box, toggles.
- **Shared app state** uses a `ChangeNotifier` plus an `InheritedNotifier` scope:
  `CartScope`, `ThemeScope`.
- **API and business logic** stay outside widgets. For example, pagination
  takes callbacks, and the "API" demo repository lives in the gallery section.

## Component checklist (85 items)

| # | Component | Implementation |
|---|---|---|
| 1 | Alert | `AppAlert` |
| 2 | Alert dialog | `AppAlertDialog`, `showAppAlertDialog` |
| 3 | Toast | `AppToast.show` |
| 4 | Snackbar | `showAppSnackBar` |
| 5 | Loader | `AppLoader` |
| 6 | Skeleton loader | `AppSkeleton` (+ `.listTile`, `.paragraph`, `isLoading`) |
| 7 | Error state | `AppErrorState` |
| 8 | Empty state | `AppEmptyState` |
| 9, 39 | Tooltip | `AppTooltip` |
| 10–16 | Button: rounded, rectangular, primary, secondary, outlined, text, destructive | `AppButton(shape:, variant:)` |
| 17 | Icon-only button | `AppButton.icon` |
| 18 | Loading / disabled | `AppButton(isLoading:, onPressed: null)` |
| 19 | Bottom sheet | `showAppBottomSheet`, `showAppActionSheet` |
| 20, 77 | Drawer | `AppDrawer`, `AppDrawerHeader`, `AppNavSection` |
| 21 | Modal overlay | `AppModalOverlay.show` |
| 22 | Full-screen loading overlay | `AppLoadingOverlay` (+ `.show`, `.runWithLoading`) |
| 23–25 | Badge: status, count, dot | `AppBadge`, `AppBadge.count`, `AppBadge.dot` |
| 26–29 | Card: standard, outlined, elevated, clickable | `AppCard(variant:, onTap:)` |
| 30 | Toggle switch | `AppSwitch` |
| 31, 76 | Tabs | `AppTabs`, `AppTabBar` |
| 32 | Chip | `AppChip` |
| 33 | Filter chip | `AppFilterChip`, `AppFilterChipGroup` |
| 34 | Divider | `AppDivider` |
| 35 | List tile | `AppListTile` |
| 36 | Avatar | `AppAvatar` |
| 37 | Image viewer | `AppImageViewer.open` |
| 38 | Carousel | `AppCarousel` |
| 40 | Line chart | `AppLineChart` |
| 41 | Bar chart | `AppBarChart` (grouped / stacked) |
| 42 | Pie chart | `AppPieChart` (pie / donut) |
| 43 | Area chart | `AppAreaChart` = `AppLineChart(filled: true)` |
| 44–46, 82 | Pagination: numbers, prev/next, page size, controls | `AppPagination`, `AppPaginationController`, `pageSlice` |
| 47 | Linear progress | `AppLinearProgress` |
| 48 | Circular progress | `AppCircularProgress` |
| 49 / 50 | Determinate / indeterminate | `value: 0.4` / `value: null` |
| 51 | Step progress | `AppStepProgress` |
| 52 | Chat bubble | `AppChatBubble` + `ChatMessage` |
| 53 / 54 | Sent / received | `direction:` / `isMe:` |
| 55 | Left/right alignment | `alignment: BubbleAlignment.start/end` |
| 56 | Grouped messages | `position:`, `AppChatMessageList`, `groupMessages` |
| 57 | Timestamp + delivery status | `showTimestamp`, `showStatus`, `AppBubbleStatusIcon` |
| 58 | Avatar | `showAvatar`, `AppChatAvatar` |
| 59 | Reactions | `AppBubbleReactions`, `showAppReactionPicker` |
| 60 | Collapsible content | `maxLines:`, `AppExpandableText` |
| 61 | Text + image attachments | `AppBubbleImages` |
| 62 | Text field | `AppTextField` |
| 63 | Password field | `AppPasswordField` (+ strength) |
| 64 | Search field | `AppSearchField` (debounced) |
| 65 | Multiline field | `AppTextField.multiline` |
| 66 | Dropdown | `AppDropdown<T>` |
| 67 | Checkbox | `AppCheckbox`, `AppCheckboxFormField` |
| 68 | Radio | `AppRadioGroup<T>` |
| 69 | Date picker | `AppDatePickerField` |
| 70 | Time picker | `AppTimePickerField` |
| 71 | Slider | `AppSlider`, `AppRangeSlider` |
| 72 | Validation | `AppValidators`, `AppValidationMessages` |
| 73 | App bar / header | `AppHeader` |
| 74 | Bottom navigation | `AppBottomNavBar` |
| 75 | Navigation rail | `AppNavigationRail`, `AppAdaptiveScaffold` |
| 78 | Breadcrumbs | `AppBreadcrumbs` |
| 79, 80 | Data table / sortable | `AppDataTable<T>`, `AppDataColumn<T>` |
| 81 | Pull-to-refresh | `AppRefreshWrapper` |
| 83 | Responsive helpers | `AppResponsiveLayout`, `AppResponsiveBuilder`, `AppResponsiveGrid`, `responsiveValue` |
| 84 | Confirmation dialog | `showAppConfirmDialog` → `Future<bool>` |
| 85 | Image placeholder | `AppImagePlaceholder`, `AppNetworkImage` |

## Testing

```bash
flutter test                              # everything
flutter test test/shared/widgets/forms    # one group
```

Tests live under `test/`, mirroring `lib/`. The shared helper
`test/helpers/pump_app.dart` wraps a widget in the themed app.

**Gallery tests.** Every gallery section is tested in light and dark themes.
Most groups also have a check that nothing overflows at 1.5× text scale on a
phone-width screen. `test/screens/component_gallery_screen_test.dart` checks
that changing the seed or mode recolors library components.

**Avoid `pumpAndSettle`.** Indeterminate loaders and the shimmer animation never
stop, so `pumpAndSettle` would time out. Use `pump(duration)` instead.
