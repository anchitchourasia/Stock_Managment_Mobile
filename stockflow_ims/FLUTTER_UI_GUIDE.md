# Flutter UI & Mobile Architecture Knowledge Book (`stockflow_ims`)

> **Purpose:** A structured, scratch-to-advanced Flutter & Mobile UI Design guide built alongside `stockflow_ims`. Every concept, widget, layout pattern, state flow, and API integration we build in this project is documented here with diagrams and real examples—so you can master Flutter UI from first principles to production-grade design.

---

## Table of Contents
1. [Chapter 1: Flutter Project Anatomy & How Everything Connects](#chapter-1-flutter-project-anatomy--how-everything-connects)
2. [Chapter 2: The Widget Tree & Core Layout Primitives](#chapter-2-the-widget-tree--core-layout-primitives)
3. [Chapter 3: Material 3 Theming, HTTP API Client, `ChangeNotifier` State & Login UI](#chapter-3-material-3-theming-http-api-client-changenotifier-state--login-ui)
4. [Chapter 4: Mobile Navigation (`NavigationBar` + `NavigationDrawer`), Parallel Data Loading & Role-Scoped Dashboards](#chapter-4-mobile-navigation-navigationbar--navigationdrawer-parallel-data-loading--role-scoped-dashboards)
5. [Chapter 5: Paginated Lists, Filter Chips, Dynamic Multi-Line Forms & Master-Detail Navigation](#chapter-5-paginated-lists-filter-chips-dynamic-multi-line-forms--master-detail-navigation)
6. [Chapter 6: Date Pickers, Cascading Lookups & In-Place List Updates](#chapter-6-date-pickers-cascading-lookups--in-place-list-updates)
7. [Chapter 7: Debounced Search, Inline Quick-Create Dialogs & Multi-Type Forms](#chapter-7-debounced-search-inline-quick-create-dialogs--multi-type-forms)
8. [Chapter 8: Modal Bottom Sheets, JSON Formatting, `SegmentedButton` & Clipboard CSV Export](#chapter-8-modal-bottom-sheets-json-formatting-segmentedbutton--clipboard-csv-export)
9. [Chapter 9: Replicating a Web Design System in Flutter (Paper Cards, `AnimatedContainer` & Custom Bottom Sheets)](#chapter-9-replicating-a-web-design-system-in-flutter-paper-cards-animatedcontainer--custom-bottom-sheets)
10. [Chapter 10: Workflow Notification Polling, Quick Jump Search & Branded Dark Drawers](#chapter-10-workflow-notification-polling-quick-jump-search--branded-dark-drawers)
11. [Chapter 11: Interactive `CustomPainter` Donut Charts & Silent Auto-Refresh](#chapter-11-interactive-custompainter-donut-charts--silent-auto-refresh)
12. [Chapter 12: Optimistic Locking (`409`) Recovery & Stock Health Indicators](#chapter-12-optimistic-locking-409-recovery--stock-health-indicators)
13. [Chapter 13: QR Print Preview Sheets, Live Line Totals & FIFO Stock Validation](#chapter-13-qr-print-preview-sheets-live-line-totals--fifo-stock-validation)
14. [Chapter 14: Visual Workflow Timelines (`IntrinsicHeight` + Station Steppers)](#chapter-14-visual-workflow-timelines-intrinsicheight--station-steppers)
15. [Chapter 15: Consistent Multi-Module Polish (`SpotlightTabs`, `SmartDateRangeBar` & `ConfirmActionSheet`)](#chapter-15-consistent-multi-module-polish-spotlighttabs-smartdaterangebar--confirmactionsheet)
16. [Chapter 16: Selective 3D Depth (`StockFlow3dCube` & Reduced-Motion Support)](#chapter-16-selective-3d-depth-stockflow3dcube--reduced-motion-support)
17. [Chapter 17: Full-Screen 3D Parallax, Liquid Glass Cards, Skeleton Loaders & Adaptive Launcher Icons](#chapter-17-full-screen-3d-parallax-liquid-glass-cards-skeleton-loaders--adaptive-launcher-icons)
18. [Chapter 18: Midnight Glass Hub, Home Module Cards & Dispatch Traceability](#chapter-18-midnight-glass-hub-home-module-cards--dispatch-traceability)

---

## Chapter 1: Flutter Project Anatomy & How Everything Connects

### 1.1 Folder Structure (`stockflow_ims`)
```text
stockflow_ims/
├── android/                  # Native Android host project (Gradle, AndroidManifest.xml, Kotlin)
├── ios/                      # Native iOS host project
├── lib/                      # ALL your Dart & Flutter UI code lives here
│   └── main.dart             # App entry point: void main() => runApp(MyApp())
├── test/                     # Widget & unit tests
├── pubspec.yaml              # Dependencies, fonts, images/assets, SDK constraints
├── androidlog.md             # Living Android Studio & project change log
└── FLUTTER_UI_GUIDE.md       # This knowledge book
```

### 1.2 How Flutter Runs on Android (Architecture Diagram)
Unlike web frameworks (like Angular) that render HTML/CSS inside a browser DOM, Flutter compiles Dart into native ARM/x86_64 machine code and draws every pixel itself using its rendering engine (Impeller/Skia) inside a single native Android `MainActivity`.

```mermaid
flowchart LR
    A["Dart Code (lib/main.dart)"] --> B["Flutter Framework (Widgets, Material 3, Layout)"]
    B --> C["Flutter Engine (Impeller / Skia C++)"]
    C --> D["Android MainActivity (Canvas / Surface)"]
    B -- "HTTP / REST (JSON)" --> E["API Gateway (192.168.8.28:8080)"]
```

### 1.3 Key Files You Already Configured
- **`pubspec.yaml`**: Like `package.json` in Angular. Declares Dart packages (e.g., `http`, `shared_preferences`), app assets, and `uses-material-design: true`.
- **`android/app/src/main/AndroidManifest.xml`**: Declares app permissions (`INTERNET`) and `android:usesCleartextTraffic="true"` so Android allows `http://` (non-HTTPS) calls to `192.168.8.28:8080`.
- **`android/gradle.properties`**: Configures Gradle JVM memory (`-Xmx1536m`), Kotlin daemon memory (`-Xmx1024m`), and proxy settings.

---

## Chapter 2: The Widget Tree & Core Layout Primitives

### 2.1 Everything in Flutter is a Widget
In Flutter, **UI = f(state)**. You don't mutate DOM elements manually; instead, you describe a tree of immutable **Widgets**, and Flutter efficiently diffs and repaints only what changed.

```mermaid
flowchart TD
    A["MaterialApp (Theme, Routes, Title)"] --> B["Scaffold (Screen Skeleton)"]
    B --> C["AppBar (Top Bar)"]
    B --> D["Body (Main Content)"]
    B --> E["BottomNavigationBar / FloatingActionButton"]
    D --> F["SafeArea / Padding"]
    F --> G["Column (Vertical Stack)"]
    G --> H["Header Card"]
    G --> I["Expanded -> ListView.builder (Scrollable List)"]
```

### 2.2 `StatelessWidget` vs `StatefulWidget`
| Type | When to Use | Example |
| :--- | :--- | :--- |
| **`StatelessWidget`** | UI depends only on constructor inputs (`final` fields) and never changes internally. | A badge, KPI card, icon button, static header. |
| **`StatefulWidget`** | UI changes over time (user typing, loading spinner, API data, tab selection). Uses `setState(() { ... })` to trigger a rebuild. | Login form, searchable inventory list, filter tabs. |

### 2.3 The 6 Layout Primitives You Will Use 90% of the Time
1. **`Scaffold`**: Gives a screen its standard mobile structure (`appBar`, `body`, `drawer`, `bottomNavigationBar`, `floatingActionButton`).
2. **`Column` & `Row`**: Flex containers (vertical and horizontal).
   - `mainAxisAlignment`: aligns along the main direction (vertical for `Column`, horizontal for `Row`).
   - `crossAxisAlignment`: aligns perpendicular to the main direction.
3. **`Expanded` / `Flexible`**: Inside a `Column` or `Row`, tells a child to take remaining available space (prevents `RenderFlex overflowed` errors!).
4. **`Padding` & `SizedBox`**:
   - `Padding(padding: EdgeInsets.all(16), child: ...)` adds breathing room.
   - `SizedBox(height: 12)` adds fixed spacing between widgets.
5. **`Container` / `Card`**:
   - `Card` gives Material 3 elevation, rounded corners, and surface color out of the box.
   - `Container` is for custom `decoration: BoxDecoration(...)` (borders, gradients, custom radius).
6. **`ListView.builder`**: Renders long/paginated lists lazily (only builds items visible on screen—essential for smooth 60/120fps mobile scrolling).

### 2.4 Golden Rule of Flutter Constraints (Memorize This!)
> **"Constraints go down. Sizes go up. Parent sets position."**
- A parent passes min/max width & height **down** to its child.
- The child picks a size within those constraints and passes it **up**.
- **Common Beginner Trap:** Putting a `ListView` directly inside a `Column` without `Expanded` crashes because `Column` gives infinite height, and `ListView` wants to be as tall as possible. Wrapping `ListView` in `Expanded` gives it bounded height!


---

## Chapter 3: Material 3 Theming, HTTP API Client, `ChangeNotifier` State & Login UI

### 3.1 How State Drives the App (`ChangeNotifier` + `ListenableBuilder`)
Instead of manually navigating with Imperative `Navigator.push` on login/logout, our root widget (`StockFlowApp` in `lib/main.dart`) listens to `AuthStore` and `ThemeStore`:

```mermaid
flowchart TD
    A["StockFlowApp (ListenableBuilder)"] -->|"!authStore.isInitialized"| B["_SplashScreen"]
    A -->|"!authStore.isAuthenticated"| C["LoginScreen"]
    A -->|"authStore.isAuthenticated"| D["HomePlaceholderScreen (Phase 2: Dashboard Shell)"]
    C -->|"authStore.login() -> notifyListeners()"| A
    D -->|"authStore.logout() -> notifyListeners()"| A
```

- **`ChangeNotifier`** (like an Angular `BehaviorSubject` / `signal` service): holds state (`_session`, `_mode`) and calls `notifyListeners()` whenever it changes.
- **`ListenableBuilder`**: wraps `MaterialApp` and automatically rebuilds whenever `AuthStore` or `ThemeStore` notifies—so logging in or logging out immediately swaps the active screen!

### 3.2 Material 3 Design System (`lib/core/theme/app_theme.dart`)
- **`ColorScheme.fromSeed(seedColor: brandPrimary, brightness: ...)`**: Generates a harmonious palette of `primary`, `primaryContainer`, `surface`, `errorContainer`, and `onSurfaceVariant` for both Light and Dark modes.
- **`CardThemeData` & `InputDecorationTheme`**: Defined once in `ThemeData` so every `Card` (20px radius, subtle border) and every `TextFormField` (14px rounded border) looks consistent across all screens without repeating styling code.
- **Tabular Figures (`FontFeature.tabularFigures()`)**: Ensures numbers in KPIs and tables align vertically without jitter when values update.

### 3.3 Clean REST Networking (`lib/core/network/api_client.dart`)
- **Envelope Unwrapping**: Every endpoint returns `ApiResponse<T>` (`{ success, data, error }`). `ApiClient._send` checks HTTP status + `apiRes.success`, unwraps `data`, and passes it to a typed `parser` callback.
- **Header Injection without Circular Dependencies**: `ApiClient` takes a `Map<String, String> Function() authHeadersProvider` callback from `AuthStore` to attach `X-Emp-Code` and `X-Roles` on every request.
- **Error Mapping**: Translates `SocketException`, `TimeoutException`, `401`, `403`, `400`, `409`, and `429` into clean `ApiException` messages for the UI.

### 3.4 Mobile Form & Keyboard Best Practices (`lib/features/login/login_screen.dart`)
1. **`SafeArea` + `SingleChildScrollView`**: Prevents the notch/status bar from overlapping content and prevents `RenderFlex overflowed` when the Android soft keyboard slides up.
2. **`ConstrainedBox(maxWidth: 420)`**: Keeps the login card centered and readable on both phones (`Pixel_6a`) and wider tablets.
3. **`Form` + `GlobalKey<FormState>` + `TextFormField.validator`**: Built-in declarative validation (`Employee Code is required`, `digitsOnly` input formatter).
4. **`FocusScope.of(context).unfocus()`**: Dismisses the Android keyboard when the user taps **Sign In**.
5. **Loading Guard**: Disables input fields and replaces button text with a `CircularProgressIndicator` while `_isLoading` is true so users cannot double-submit.


---

## Chapter 4: Mobile Navigation (`NavigationBar` + `NavigationDrawer`), Parallel Data Loading & Role-Scoped Dashboards

### 4.1 Mapping a 12-Item Web Sidebar to Mobile (`lib/features/shell/app_shell.dart`)
Phone screens only have room for **3 to 5 bottom tabs**. Putting 8–12 items in a bottom bar crowds icons and truncates labels. We solve this with a **two-tier navigation pattern**:

```mermaid
flowchart LR
    A["AppShell (Scaffold)"] --> B["NavigationBar (Bottom: 3-4 Primary Tabs)"]
    A --> C["NavigationDrawer (Slide-out: All Role-Permitted Modules)"]
    B --> D["Dashboard | Requests | Inventory | Returns"]
    C --> E["+ Stock IN | Stock OUT | Audit Logs | Reports | Sign Out"]
```

- **Dynamic Role Filtering:** `_buildDestinations()` checks `authStore.canViewInventory`, `canReceiveStock`, `canIssueStock`, and `canViewAuditLogs` so unauthorized modules never even appear in the UI.

### 4.2 Parallel API Fetching with `Future.wait` (`lib/features/dashboard/data/dashboard_service.dart`)
Like `forkJoin` in Angular RxJS, Dart uses `Future.wait([...])` to fire multiple HTTP calls at the same time instead of waiting one-by-one:
- Calls `getSummary()` + `getAnalytics()` in parallel.
- For warehouse roles (`!deptScopedOnly`), also calls `getStockLedger()` + `getExpiringStock()` with `.catchError(...)` fallback so a non-critical error never blanks the whole dashboard.

### 4.3 Scrollable Dashboard Layout Patterns (`lib/features/dashboard/dashboard_screen.dart`)
1. **`RefreshIndicator` + `ListView(physics: AlwaysScrollableScrollPhysics())`:** Gives native Android pull-to-refresh even when content is shorter than the screen.
2. **`GridView.count` inside `ListView`:** Because `ListView` already scrolls vertically, any nested `GridView` MUST set `shrinkWrap: true` and `physics: const NeverScrollableScrollPhysics()`—otherwise the nested grid steals scroll gestures or crashes with unbounded height!
3. **Mobile-First Data Visualization:** Instead of a tiny desktop 3D donut chart, `LinearProgressIndicator` bars inside a `Card` let users read category names and exact percentages at a glance on a 1080×2400 phone screen.
4. **Reusable Components (`lib/shared/widgets/`):** `KpiCard`, `StatusBadge`, and `EmptyStateView` keep screen files small and guarantee consistent spacing, colors, and `tabularFigures` across every module.


---

## Chapter 5: Paginated Lists, Filter Chips, Dynamic Multi-Line Forms & Master-Detail Navigation

### 5.1 Master-Detail Navigation with Result Return (`Navigator.push<bool>`)
When a user taps a request card to open `RequestDetailScreen` and approves/rejects it, the list behind it needs to refresh:

```mermaid
sequenceDiagram
    participant List as RequestsScreen
    participant Detail as RequestDetailScreen
    List->>Detail: final changed = await Navigator.push<bool>(...)
    Note over Detail: User approves/rejects -> sets _didMutate = true
    Detail-->>List: Navigator.pop(context, _didMutate)
    List->>List: if (changed == true) _loadInitial()
```

- Using `PopScope(canPop: false, onPopInvokedWithResult: ...)` ensures that **both** the AppBar Back button and the Android system Back gesture return `_didMutate` cleanly!

### 5.2 Horizontal Filter Chips & Pagination (`requests_screen.dart`)
- **Horizontal `FilterChip` bar:** Wrap a horizontal `ListView.separated` inside a fixed-height `SizedBox(height: 54)` above `Expanded(child: ...)`.
- **Bottom-padded `ListView` with FAB:** Add `padding: EdgeInsets.fromLTRB(16, 4, 16, 88)` so the `FloatingActionButton` never covers the last card or the "Load More" button.

### 5.3 Dynamic Multi-Line Forms (`request_form_screen.dart`)
- Each line item is backed by a small `_DraftLine` helper holding its own `TextEditingController`s (`qtyController`, `remarksController`) and `itemId`.
- **Memory Rule:** Always `.dispose()` controllers both when a user deletes a single line item AND inside `State.dispose()` when leaving the screen.
- **Create vs Edit Reuse:** Passing an optional `existingRequest` lets one form screen handle both **New Request** (`POST`) and **Resubmit `MODIFY` Request** (`PUT`).


---

## Chapter 6: Date Pickers, Cascading Lookups & In-Place List Updates

### 6.1 Native Material Date Picker (`stock_in_form_screen.dart`)
- Use `await showDatePicker(context: context, initialDate: ..., firstDate: ..., lastDate: ...)` inside a tappable `ListTile` for Receipt Date and Expiry Date.
- Format dates cleanly as `YYYY-MM-DD` for REST APIs, and offer a clear (`Icons.clear`) button for optional dates like `expiryDate`.

### 6.2 Cascading Async Lookups (`stock_out_form_screen.dart`)
When selecting an Approved Request triggers loading its pending items and then fetching available FIFO batches per item:
1. Fetch the request detail (`getRequestById`).
2. Filter items with `(approvedQty - issuedQty) > 0`.
3. Fire `Future.wait(pendingItems.map((it) => getAvailableBatches(it.stockId)))` so all FIFO batch dropdowns populate together, auto-selecting `batches.first.stockInId` (oldest batch first).

### 6.3 Smooth In-Place Row Updates (`stock_in_screen.dart`)
When the user taps **Mark QR Printed**, we don't need to reload the entire list from page 0:
```dart
setState(() {
  _records = _records
      .map((r) => r.stockInId == updated.stockInId ? updated : r)
      .toList();
});
```
Replacing only the updated item in `_records` keeps the user's scroll position intact and feels instant.


---

## Chapter 7: Debounced Search, Inline Quick-Create Dialogs & Multi-Type Forms

### 7.1 Search + Pagination Together (`catalog_screen.dart`)
When a list supports both **text search** and **pagination**, every new search query must reset `page = 0` and clear the previous list:
- Keep `_searchController` in `State` and dispose it in `dispose()`.
- Use `onChanged` (or a `Timer` debounce) to trigger `_loadInitial()` so the backend queries `GET /items?q=...&page=0&size=20`.

### 7.2 Inline Quick-Create Dialogs Without Leaving a Form (`catalog_item_form_screen.dart`)
While creating an Item, a user might realize their Category or Sub-Category doesn't exist yet. Instead of forcing them to abandon the form:
1. Place an `IconButton.filledTonal` next to the `DropdownButtonFormField`.
2. Open `showDialog<String>(...)` with a single `TextField`.
3. `POST` the new Category/Sub-Category, append it to `_categories` / `_subCategories`, and immediately set `_selectedCategoryId = created.id` inside `setState(...)`.

### 7.3 Cascading Dropdown Safety (`Category` → `Sub-Category`)
When the parent dropdown (`_selectedCategoryId`) changes, always check whether the currently selected child (`_selectedSubCategoryId`) still belongs to `_filteredSubCategories`—if not, reset `_selectedSubCategoryId = null` before `DropdownButtonFormField` rebuilds, otherwise Flutter throws an assertion error because the selected `value` is missing from `items`.

### 7.4 Switching Modes in a Single Form (`return_form_screen.dart`)
Supporting both `DEPARTMENT_RETURN` (returning issued items from a department) and `SUPPLIER_RETURN` (returning stock batches to a vendor) in one screen:
- Use a `SegmentedButton<String>` or `DropdownButtonFormField` for `returnType`.
- Reset line items cleanly when switching types so batch/eligible-item state never leaks across modes.


---

## Chapter 8: Modal Bottom Sheets, JSON Formatting, `SegmentedButton` & Clipboard CSV Export

### 8.1 Inspecting Rich Payloads with `showModalBottomSheet` + `DraggableScrollableSheet` (`audit_logs_screen.dart`)
Instead of navigating to a separate screen just to inspect an audit entry's `oldValue` / `newValue`:
1. Call `showModalBottomSheet(isScrollControlled: true, useSafeArea: true, ...)` so the sheet can grow up to ~92% of screen height.
2. Wrap the sheet body in `DraggableScrollableSheet(expand: false, initialChildSize: 0.65, ...)` and pass its `controller` to `ListView(controller: controller)` so dragging the list smoothly resizes and scrolls the sheet.
3. Pretty-print raw JSON strings with `const JsonEncoder.withIndent('  ').convert(jsonDecode(raw))` inside a `SelectableText` with a monospace font so users can read and copy values easily.

### 8.2 Switching Report Views with Material 3 `SegmentedButton` (`reports_screen.dart`)
When a single screen has 2–3 distinct data views (`Ledger`, `Usage`, `Monthly`) that share the same top KPIs and pull-to-refresh:
- Use `SegmentedButton<int>` bound to `_selectedSection` instead of nesting a `TabBarView` inside a `ListView` (which avoids nested vertical-scroll conflicts).
- Render the active section conditionally inside the main `ListView` children (`if (_selectedSection == 0) ... else if ...`).

### 8.3 Zero-Dependency CSV Export via `Clipboard.setData` (`reports_screen.dart`)
On mobile, exporting tabular reports to CSV using `StringBuffer` + `Clipboard.setData(ClipboardData(text: buf.toString()))` gives instant sharing into Excel, Sheets, WhatsApp, or email without adding heavy native file-picker or storage permissions.


---

## Chapter 9: Replicating a Web Design System in Flutter (Paper Cards, `AnimatedContainer` & Custom Bottom Sheets)

### 9.1 Translating CSS Elevation & Borders to `ThemeData` (`app_theme.dart`)
Web CSS uses `box-shadow`, `border-radius: 22px`, and `1px solid rgba(...)` on every card. In Flutter, setting `cardTheme`, `navigationBarTheme`, `bottomSheetTheme`, and `dialogTheme` once in `AppTheme.light()` / `AppTheme.dark()` automatically upgrades every screen without duplicating styling—and `surfaceTintColor: Colors.transparent` removes Material 3's default tinted wash so `#FCFCFA` stays crisp warm white.

### 9.2 Animated Pill Tabs (`spotlight_tabs.dart`)
Using `AnimatedContainer(duration: Duration(milliseconds: 220), curve: Curves.easeOutCubic)` inside a `SingleChildScrollView(scrollDirection: Axis.horizontal)` replicates the web `.spotlight-bar` with smooth transitions and zero horizontal overflow on narrow phones.

### 9.3 Returning Structured Results from Modal Bottom Sheets (`confirm_action_sheet.dart`)
`showModalBottomSheet<bool>` combined with a `Form` and `MediaQuery.of(ctx).viewInsets.bottom` padding ensures that when a user types rejection/modification remarks on Android, the keyboard pushes the sheet up cleanly instead of covering the Confirm button.


---

## Chapter 10: Workflow Notification Polling, Quick Jump Search & Branded Dark Drawers

### 10.1 Periodic Polling with `Timer.periodic` (`app_shell.dart`)
To keep the notification bell badge fresh without WebSockets:
- Start `Timer.periodic(const Duration(seconds: 20), (_) => _refreshNotifications())` in `initState()`.
- Always cancel `_pollTimer?.cancel()` in `dispose()` and check `if (!mounted) return;` after `await` so background timers never call `setState` on a disposed widget.

### 10.2 Stateful Bottom Sheets (`StatefulBuilder`)
Inside `showModalBottomSheet`, the `builder` runs once—typing into a Quick Jump search `TextField` won't rebuild the list unless you wrap the sheet contents in `StatefulBuilder(builder: (ctx, setSheetState) { ... })` and call `setSheetState(() => query = v)` in `onChanged`.


---

## Chapter 11: Interactive `CustomPainter` Donut Charts & Silent Auto-Refresh

### 11.1 Drawing a Donut Chart with `CustomPainter` (`category_donut_chart.dart`)
- Use `canvas.drawArc(rect, startAngle, sweep, false, paint)` with `PaintingStyle.stroke` and `strokeWidth = 22` (expanding to `26` when selected) to draw clean, gap-separated arcs without needing a third-party charting package.
- Overlay a `Stack(alignment: Alignment.center)` with the dynamic center value (`Total Value` or the tapped slice's `percent%` + `name`).

### 11.2 Silent Background Refresh (`dashboard_screen.dart`)
Passing `{bool silent = false}` to `_loadData` skips `setState(() => _isLoading = true)` when `_bundle != null`, so the 10-second `Timer.periodic` refresh updates KPIs and alerts smoothly in place without flashing a loading spinner.


---

## Chapter 12: Optimistic Locking (`409`) Recovery & Stock Health Indicators

### 12.1 Handling `409 CONCURRENT_MODIFICATION` in Mobile Forms (`catalog_item_form_screen.dart`)
When two users edit the same catalog item, `PUT /items/{id}` rejects stale `version` numbers with HTTP `409`:
- Catch `ApiException` and check `e.statusCode == 409`.
- Store a mutable `_currentItem` in `State` (instead of reading `widget.existingItem` directly) so tapping **Refresh Item** can fetch `getItemById(id)`, update `_currentItem`, repopulate all `TextEditingController`s with the latest `version`, and let the user re-submit without losing their place.

### 12.2 Visual Stock Health Bars (`catalog_screen.dart`)
Computing `healthRatio = (qty / (minLvl * 2)).clamp(0.0, 1.0)` with color thresholds (`dangerRed` for blocked/zero, `warningAmber` for low stock, `successGreen` for healthy) lets warehouse staff scan stock health at a glance without reading dense tables.


---

## Chapter 13: QR Print Preview Sheets, Live Line Totals & FIFO Stock Validation

### 13.1 Interactive QR Label Preview (`stock_in_screen.dart`)
Tapping a Stock IN batch card opens a modal bottom sheet displaying the `<ITEM_CODE>|<STOCK_IN_ID>` QR payload, batch metadata, **Copy QR**, and **Mark Printed**—keeping the list clean while preserving the full web QR preview workflow.

### 13.2 Live Grand Totals & FIFO Batch Validation (`stock_in_form_screen.dart`, `stock_out_form_screen.dart`)
- Calling `setState(() {})` in `onChanged` on quantity/rate inputs lets the `Grand Total` and per-line `Rate × Qty` totals update on every keystroke.
- Checking `qty > batch.remainingQty` before `POST /stock-out` catches over-issues immediately on the device with a clear message.


---

## Chapter 14: Visual Workflow Timelines (`IntrinsicHeight` + Station Steppers)

### 14.1 Vertical Timeline Rails with `IntrinsicHeight` (`workflow_tracker.dart`)
In a vertical timeline, the left connector line needs to match the exact height of the right-hand content (which varies when a remark is present):
- Wrap each step `Row` in `IntrinsicHeight` with `crossAxisAlignment: CrossAxisAlignment.stretch`.
- Inside the left rail `Column`, wrap the vertical line `Container(width: 2)` in `Expanded`—it automatically stretches to match the exact height of the `StatusBadge` + remark card on the right!


---

## Chapter 15: Consistent Multi-Module Polish (`SpotlightTabs`, `SmartDateRangeBar` & `ConfirmActionSheet`)

### 15.1 Reusing Shared Primitives Across Every Feature
By building `SpotlightTabs<T>`, `SmartDateRangeBar`, `showConfirmActionSheet()`, and `CountBadge` once in `lib/shared/widgets/`, we gave **Item Master**, **Stock IN/OUT**, **Material Requests**, **Material Returns**, **Audit Logs**, and **Reports** the exact same dark frosted tab pills, quick date presets, and bottom-sheet confirmations with zero duplicated UI code.


---

## Chapter 16: Selective 3D Depth (`StockFlow3dCube` & Reduced-Motion Support)

### 16.1 Isometric 3D `CustomPainter` Without Heavy Assets (`stockflow_3d_cube.dart`)
Drawing the isometric cube with three shaded `Path` faces (Electric Blue top, Royal Blue left, Deep Navy right), rim-light strokes, and a blurred radial shadow gives crisp vector 3D depth at any DPI with zero external `.glb` or image-loading overhead.

### 16.2 Honoring System Reduced Motion
Always check `MediaQuery.disableAnimationsOf(context)` before running idle `AnimationController.repeat()` loops so users with Android reduced-motion enabled get a clean static 3D mark.

### 16.3 5-Slot Bottom Navigation with Center 3D Action Button (`app_shell.dart` & `dashboard_screen.dart`)
- **Custom 5-Slot Bar:** Replaced the standard 4-item `NavigationBar` with a `BottomAppBar`-style custom bar (`Home`, `Inventory`, elevated center Royal Blue 3D quick-action button, `Reports`, `More` drawer trigger) so high-frequency actions (`Stock IN`, `Stock OUT`, `New Request`, `New Return`) are one tap away from any screen.
- **Role-Gated Dashboard Quick Actions:** Added `_buildQuickActions()` directly below the 2×2 KPI grid in `DashboardScreen`, hiding warehouse-only actions (`Stock IN`, `Stock OUT`) for roles without permission.


---

## Chapter 17: Full-Screen 3D Parallax, Liquid Glass Cards, Skeleton Loaders & Adaptive Launcher Icons

### 17.1 9:16 3D Parallax Backdrop (`login_screen.dart`)
To create a full-screen 3D facility backdrop without revealing edges during tilt:
- Wrap `Image.asset(..., fit: BoxFit.cover, cacheWidth: 1080)` inside `AspectRatio(aspectRatio: 9 / 16)` + overscan `Transform.scale(scale: 1.12)` + `Transform(transform: Matrix4.identity()..setEntry(3, 2, 0.0009)..rotateX(pitch)..rotateY(yaw))`.
- Using `cacheWidth: 1080` prevents large raw PNGs (like `heg.png`) from decoding an oversized texture into mobile GPU memory.

### 17.2 Black-Tinted Liquid Glass Card (`BackdropFilter`)
- Combine `ClipRRect(borderRadius: ...)` + `BackdropFilter(filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22))` + a translucent black gradient (`0.44` → `0.30` alpha) and a subtle white specular rim border (`0.24` alpha).
- Style form fields and labels on top of dark glass with crisp white text and subtle frosted fills (`Colors.white.withValues(alpha: 0.12)`) for high contrast.

### 17.3 Lightweight Skeleton Loaders & Constraint-Safe Buttons
- **`StockFlowListSkeleton` (`stockflow_loading_skeleton.dart`):** Uses an `AnimationController` `Color.lerp` pulse (falling back to static color when `MediaQuery.disableAnimationsOf(context)` is true).
- **`FilledButton` inside `Row`s (`app_theme.dart`):** Never use `Size.fromHeight(48)` in a global `FilledButtonThemeData` because `fromHeight` sets `width = double.infinity`, which crashes `FilledButton.tonalIcon` inside a `Row` (`BoxConstraints forces an infinite width`). Use `Size(64, 48)` instead—buttons in `Column(crossAxisAlignment: CrossAxisAlignment.stretch)` still stretch full-width!

### 17.4 Android Adaptive Launcher Icons (`mipmap-anydpi-v26`)
Android 8+ devices ignore legacy `mipmap-*/ic_launcher.png` when `mipmap-anydpi-v26/ic_launcher.xml` exists. Always update **both** `mipmap-*/ic_launcher.png` (48–192 px) **and** `drawable-*/ic_launcher_foreground.png` (108–432 px) alongside `values/colors.xml` (`ic_launcher_background`).

### 17.5 Applying Multi-Palette Trials via `AppTheme` (`COLOR_PALETTES.md`)
When testing new color palettes (such as **Palette 01 — Warm Charcoal & Marigold**), keep all semantic roles in `AppTheme` (`canvasLight`, `paperLight`, `spotlightBg`, `brandPrimary`, `brandAccent`, `onBrandPrimary`, `pewterBorder`) and override `ColorScheme.fromSeed(...).copyWith(primary: ..., onPrimary: ..., onSurface: ..., onSurfaceVariant: ...)` in both `light()` and `dark()`. Explicit `onSurfaceVariant`, `inputDecorationTheme`, `chipTheme`, `outlinedButtonTheme`, and `snackBarTheme` in `dark()` ensure labels, borders, and bottom-nav icons never disappear in Night Mode.

### 17.6 Margin-Inspired Motion & Chart Patterns (`stockflow_spline_chart.dart`)
- **Catmull-Rom Spline (`_SplinePainter`):** Converts discrete monthly points into smooth cubic Bezier curves using `cp1 = p1 + (p2 - p0) / 6` and `cp2 = p2 - (p3 - p1) / 6`, paired with a vertical gradient area fill, dashed guide line, double-ring marker dot, and `AnimatedPositioned` tooltip pill.
- **Segmented Milestone Bar (`workflow_tracker.dart`):** Uses 4 equal/proportional `Expanded` segments (`height: 6`, `4 px` gap) that animate color transitions across workflow stages.
- **Floating Pill Dock (`app_shell.dart`):** Wraps the bottom navigation `Row` in a floating `Container` (`margin: EdgeInsets.fromLTRB(12, 0, 12, 10)`, `borderRadius: 28`) inside `SafeArea(top: false)`.

---

## Chapter 18: Midnight Glass Hub, Home Module Cards & Dispatch Traceability

### 18.1 Ambient Frosted Glass Architecture (`glass_card.dart`)
Frosted glass needs soft depth behind it so translucent surfaces catch light:
- **`AmbientGlassBackground`:** Places a deep `#091417` (*Midnight Edition*) canvas with subtle `IgnorePointer` radial aura pools (`#B8C7D2` *Winter Blizzard* and `#8F8578` *Schooner*) behind the `AppShell` and form screens.
- **`GlassCard`:** Combines a translucent white gradient (`0.09` → `0.035` alpha), a `1px` specular rim (`0.13` alpha), optional radial accent glow, optional `BackdropFilter(sigmaX: 16, sigmaY: 16)` (enabled selectively on hero cards and the floating nav dock for smooth 60fps scrolling), and `AnimatedScale` press feedback.

### 18.2 Dedicated Home Hub First (`home_hub_screen.dart` & `app_shell.dart`)
- **Home First (`_activeKey = 'home'`):** After login, users land on `HomeHubScreen` featuring a blurred **Identity Glass Card** (Avatar / HEG logo, name, department, `EMP-<code>`, role pills) and an **Explore Modules** 2-column grid of interactive `GlassCard` widgets for every role-accessible section (`Dashboard`, `Requests`, `Inventory`, `Returns`, `Stock IN`, `Dispatch`, `Audit Logs`, `Reports`, `Profile`, `Settings`).
- **Back-to-Home Ergonomics:** Tapping any module opens it with a 1-tap `Back to Home` arrow in `AppBar.leading`, while the frosted bottom dock keeps `Home`, `Dashboard`, the Center QR Orb, `Inventory`/`Requests`, and `More` within thumb reach.

### 18.3 Multi-Palette Domain Mapping (`app_theme.dart` & `COLOR_PALETTES.md`)
- **Core Theme — Palette 07 (`Professional Analyzing Financial Data`):** `#091417` (*Midnight Edition*), `#353434`/`#22292B` (*Jet*), `#B8C7D2` (*Winter Blizzard*), `#A7B1B3` (*Mirror Mirror*), `#8F8578` (*Schooner*), `#565A5A` (*Carbon Dating*).
- **Warehouse & Operations (`Construction Site`):** `steelBlue` (`#9EB9E1`) for `Inventory`, `industrialAmber` (`#B78747`) for `Stock IN`, `steelSlate` (`#92ACCB`) for `Dispatch`, and `industrialBronze` (`#70594B`) for `Returns` & batch metrics.
- **Executive & Governance (`Professional Workplace`):** `workplaceSilver` (`#B5BCC1`), `workplacePlatinum` (`#DBDFE1`), and `workplacePewter` (`#8D8E8F`) for `Audit Logs`, `Reports`, and `Settings`.

### 18.4 Dispatch Records & 3-Section Trace Modal (`stock_out_screen.dart`)
- Replaced the flat Stock OUT list with **Dispatch Records**:
  - 4 `KpiCard`s (`Requests Dispatched`, `Total Units Issued`, `Total Issued Value`, `Source Batches Used`).
  - Scalable filter bar (`Item / Batch ID / QR / Invoice`, `Request ID`, `Emp Code`, `Out Date Range`, `Clear`).
  - **Request-Grouped Ledger** (grouped by `Request ID`, combining same `itemId + stockInId` rows, with CSV export).
  - **`_DispatchTraceSheet` (`Trace` modal):** 1. *Stock Issued Details*, 2. *Dispatched Items & Stock IN Batch Details* (QR, status, dates, vendor, invoice, received/remaining/expired qtys), and 3. *Request & Approval History* (`WorkflowTracker`).

### 18.5 Periodic Expired-Batch Reconciliation (`dashboard_screen.dart`) & Clean Forms (`request_form_screen.dart`)
- **`_maybeAutoReconcileExpired()`:** For `ADMIN`, `STOREKEEPER`, and `AUDITOR`, silently triggers `POST /inventory-service/api/v1/stock-in/reconcile-expired` on init and every 15 minutes (throttled via `SharedPreferences` `ims_last_expiry_reconcile_ts`).
- **Glass Form Ergonomics (`request_form_screen.dart`):** Replaced nested outlined metadata boxes with a compact `Request Details` glass card (date pill + full-width metadata lines) and 2-column `Qty *` + `Remarks` line-item cards.

### 18.6 ERP Item Code & Store (Baan PO) Stock IN Mode (`catalog_item_form_screen.dart`, `stock_in_form_screen.dart`)
- **ERP Item Code (`CatalogItem`):** Added optional `erpItemCode` (`e.g., ERP-1001`) across `CatalogItem`, Item Master form, item cards, and detail sheet.
- **Transaction Type Toggle (`StockInFormScreen`):** Starts unselected (`null`) with a prompt until the user chooses **`Purchase (Vendor)`** or **`Store (Baan PO)`**. In `STORE` mode, `GET /stock-in/store-po/lookup` fetches `StorePoLookup` details, blocks unmapped/exhausted POs, auto-fills `Receive Qty` and `Rate`, and submits `transactionType: 'STORE'` with `poNumber` / `poLineNumber` (`vendorId: null`). `StockInScreen` displays `Transaction Type`, `PO Number / Line`, and `storeVendor` in cards and CSV exports.

### 18.7 GLSL Fragment Shader Liquid Glass Dock (`shaders/liquid_glass.frag`, `liquid_glass_bar.dart`)
- **Shader Registration (`pubspec.yaml`):** Registered `shaders/liquid_glass.frag` under `flutter.shaders`.
- **Shader Math (`liquid_glass.frag`):** Uses `#include <flutter/runtime_effect.glsl>` and a signed-distance rounded-pill (`sdRoundBox`) to render a Fresnel specular rim, subtle chromatic edge dispersion, and a slow caustic sheen driven by `uSize` and `uTime`.
- **`LiquidGlassBar` (`liquid_glass_bar.dart`):** Caches `FragmentProgram.fromAsset`, pauses `AnimationController` when `MediaQuery.disableAnimationsOf(context)` is true, layers the `CustomPaint` shader over `BackdropFilter(sigmaX: 24, sigmaY: 24)`, and pairs with `Scaffold(extendBody: true)` in `app_shell.dart`.

### 18.8 Claymorphism on the Dashboard (`clay_card.dart`, `dashboard_screen.dart`, `category_donut_chart.dart`)
- **Core Recipe:** Authentic Claymorphism needs a soft matte mid-light canvas (`#E7EDF6` → `#EDF1F8` → `#F3F0F7`) so both **dual outer shadows** show clearly — a soft cool drop shadow (`offset: (6, 9)`, `blurRadius: 18`) on the bottom-right and a bright white highlight (`offset: (-5, -5)`, `blurRadius: 14`) on the top-left.
- **Inflated Faces & Rim:** Each `ClayCard` combines a 3-stop top-left-to-bottom-right linear gradient, a crisp `1.4px` translucent white border, large rounded corners (`24–28px`), and an `AnimatedScale(0.965)` press animation.
- **Scoped Override for Shared Charts:** Wrapping `StockFlowSplineChart` inside a `Theme` with `CardThemeData(color: Colors.transparent, elevation: 0, margin: EdgeInsets.zero)` lets it sit seamlessly inside a `ClayCard` without modifying its styling on other screens.
