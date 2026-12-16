# StockFlow IMS — Flutter Mobile App (`stockflow_ims`)

> **Living Project Documentation & Android Studio Change Log**
> This file is continuously maintained as the single source of truth for the `stockflow_ims` Flutter mobile application, its Android Studio & emulator configuration, backend API contracts, and chronological development logs.

---

## Agent Handoff & Standing Instructions (Read First!)
If a new agent/session takes over this workspace:
1. **Always read this file (`androidlog.md`) and `FLUTTER_UI_GUIDE.md` first** to understand the current state, emulator target (`Pixel_6a` / `emulator-5554`), and backend contract.
2. **Continuously maintain `androidlog.md`**: After every completed task or configuration/code change, append a clear entry to Section 5 (`Chronological Project & Android Studio Log`) and update any changed config tables.
3. **Continuously maintain `FLUTTER_UI_GUIDE.md` & teach in chat**: Whenever new Flutter UI, architecture, state management, or connectivity code is written, document it in `FLUTTER_UI_GUIDE.md` (with structured notes, scratch-to-advanced explanations, and diagrams) **and** explain/teach those concepts directly to the user in the terminal/chat response.

---

## 1. Project Overview & Goal

- **Project Name:** `stockflow_ims`
- **Organization / Package:** `com.heg.ims.stockflow_ims`
- **Workspace Path:** `E:\Admin System Inventory\Android Inv\stockflow_ims`
- **Reference Web App:** `E:\Admin System Inventory\assest-stock-management-system` (Angular `21.2.31` — StockFlow IMS)
- **Reference Android Setup:** `D:\coding\Company-Fullstack new\HEG`
- **Goal:** Build the mobile UI in Flutter for StockFlow IMS with full connectivity from the Android Studio Android Emulator to the live backend microservices.

---

## 2. Local Environment & Android Studio Setup

- **Flutter SDK:** `3.38.7` (stable) at `C:\flutter\flutter`
- **Dart SDK:** `3.10.7`
- **Android SDK:** `C:\Users\heg\AppData\Local\Android\Sdk`
- **CMake:** `C:\Users\heg\AppData\Local\Android\Sdk\cmake\3.22.1`
- **Available Android Emulators (`flutter emulators`):**
  - `Medium_Phone_API_36.1`
  - `Pixel_6`
  - `Pixel_6a` *(Primary / Active target — `emulator-5554`)*
  - `Pixel_8`

### Primary Emulator Profile (`Pixel_6a` / `emulator-5554`)
- **Target:** `android-36.1` (`system-images\android-36.1\google_apis_playstore\x86_64\`)
- **Resolution / Density:** `1080 x 2400` @ `420 dpi`
- **Hardware:** `4` CPU cores, `2048 MB` RAM, `228 MB` VM heap, `6G` data partition, Play Store enabled

### Opening in Android Studio
Always open **`E:\Admin System Inventory\Android Inv\stockflow_ims`** (not the parent `Android Inv` folder) so Android Studio loads:
- `.idea/modules.xml` (`stockflow_ims.iml` + `android/stockflow_ims_android.iml`)
- `pubspec.yaml`
- The Android emulator device selector

### Standard Run & Build Commands
**Clean Run on `Pixel_6a` (`emulator-5554`):**
```powershell
cd "E:\Admin System Inventory\Android Inv\stockflow_ims\android"
.\gradlew.bat --stop
cd ..
flutter clean
flutter run -d emulator-5554
```

**Release APK Build:**
```powershell
cd "E:\Admin System Inventory\Android Inv\stockflow_ims"
flutter clean
flutter pub get
flutter build apk --release
```

---

## 3. Android Configuration Applied (Synced from `HEG`)

| File | Region / Keys Configured | Purpose |
| :--- | :--- | :--- |
| `android/app/src/main/AndroidManifest.xml` | `<uses-permission android:name="android.permission.INTERNET" />`, `android:usesCleartextTraffic="true"`, `android:enableOnBackInvokedCallback="true"` | Allows network calls and plain HTTP (`http://192.168.8.28:8080`) from the Android emulator/device. |
| `android/gradle.properties` | `android.useAndroidX=true`, `android.enableJetifier=true`, corporate HTTP/HTTPS proxy (`192.168.9.112:808`), `org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=UTF-8`, `kotlin.daemon.jvmargs=-Xmx1024m`, `org.gradle.workers.max=2`, `kotlin.incremental=false` | Enables Gradle dependency resolution behind the corporate proxy and tunes JVM/Kotlin daemon memory so builds succeed alongside `emulator-5554` on a 7 GB RAM host. |
| `android/local.properties` | `sdk.dir`, `flutter.sdk`, `flutter.buildMode=debug`, `flutter.versionName=1.0.0`, `flutter.versionCode=1`, `cmake.dir` | Links Flutter SDK, Android SDK, and CMake paths for Android Studio and CLI builds. |
| `.idea/modules.xml` | `stockflow_ims.iml`, `android/stockflow_ims_android.iml` | Pre-configured by `flutter create` for Android Studio project recognition. |
| `android/settings.gradle.kts` & `android/app/build.gradle.kts` | AGP `8.11.1`, Kotlin `2.2.20`, Java `17`, `applicationId = "com.heg.ims.stockflow_ims"` | Matches `HEG` toolchain versions. |

---

## 4. Backend Architecture & API Contract

All 5 microservices are routed through the API Gateway at **`http://192.168.8.28:8080`** (verified reachable from this workstation):

| Service | Base URL |
| :--- | :--- |
| `user-service` | `http://192.168.8.28:8080/user-service/api/v1` |
| `catalog-service` | `http://192.168.8.28:8080/catalog-service/api/v1` |
| `inventory-service` | `http://192.168.8.28:8080/inventory-service/api/v1` |
| `request-service` | `http://192.168.8.28:8080/request-service/api/v1` |
| `audit-service` | `http://192.168.8.28:8080/audit-service/api/v1` |

### Auth & Standard Envelope
- **Login:** `POST /user-service/api/v1/auth/login` with `{ "empCode": <number> }`
- **Session Headers (attached to all authenticated calls):**
  - `X-Emp-Code: <empCode>`
  - `X-Roles: <comma-separated roles>`
- **Response Wrapper (`ApiResponse<T>`):** `{ success, data, error: { code, message, details[] }, correlationId, timestamp }`
- **Pagination Wrapper (`PageResult<T>`):** `{ content[], page, size, totalElements, totalPages, last }`
- **Roles:** `ADMIN`, `APPROVER`, `ITEMISSUER`, `ITEMRECEIVER`, `STOREKEEPER`, `AUDITOR`, `REQUESTER`

### Target Modules (from Angular Web App)
1. **Login** (`/login`) — Employee code sign-in
2. **Dashboard** (`/dashboard`) — KPIs, category valuation, top used items, low-stock alerts, analytics, recent activity
3. **Item Master** (`/inventory`) — Categories, sub-categories, units, vendors, departments, items CRUD, block/unblock
4. **Stock IN** (`/stock-in`) — Receive batches, invoice upload, QR print flag, stock summary/low/expiring/valuation/ledger
5. **Stock OUT** (`/stock-out`) — FIFO batch selection and stock issue against approved requests
6. **Material Requests** (`/material-requests`) — 2-stage workflow (`PENDING_HOD`, `MODIFY`, `HOD_APPROVED`, `APPROVED`, `PARTIALLY_ISSUED`, `ISSUED`, `REJECTED`, `CANCELLED`)
7. **Material Returns** (`/material-returns`) — `DEPARTMENT_RETURN` / `SUPPLIER_RETURN`, eligible return items, draft/receive/approve/cancel
8. **Audit Logs** (`/audit-logs`) — Filtered audit logs with old/new JSON diff
9. **Reports** (`/reports`) — Export & reporting

---

## 5. Chronological Project & Android Studio Log

### 2026-12-14 — Session 1: Project Analysis, Scaffolding & Android Studio Config
1. **Context Analysis:**
   - Inspected `E:\Admin System Inventory\assest-stock-management-system` (`README.md`, `package.json`, `FRONTEND_BACKEND_INTEGRATION_GUIDE.md`, `environment.ts`, `environment.development.ts`, `app.routes.ts`, and `src/app/services/*.ts`).
   - Verified `http://192.168.8.28:8080/user-service/api/v1/auth/login` is reachable (`200` on `OPTIONS`).
   - Verified local Flutter `3.38.7`, Dart `3.10.7`, `adb`, and 4 Android emulators (`Medium_Phone_API_36.1`, `Pixel_6`, `Pixel_6a`, `Pixel_8`).
2. **Flutter Project Created:**
   - Created `E:\Admin System Inventory\Android Inv\stockflow_ims` with `--org com.heg.ims`.
3. **Android Studio & Emulator Connectivity Configured (from `D:\coding\Company-Fullstack new\HEG`):**
   - Updated `android/app/src/main/AndroidManifest.xml` (added `INTERNET` permission, `usesCleartextTraffic="true"`, `enableOnBackInvokedCallback="true"`).
   - Updated `android/gradle.properties` (added Jetifier, corporate proxy `192.168.9.112:808`, JVM args, `kotlin.incremental=false`).
   - Updated `android/local.properties` (added `flutter.buildMode`, `flutter.versionName`, `flutter.versionCode`, `cmake.dir`).
4. **Documentation & Emulator Target:**
   - Created and renamed living log to `androidlog.md`.
   - Recorded primary emulator target `Pixel_6a` (`emulator-5554`, `android-36.1`, `1080x2400` @ `420dpi`) and standard `gradlew.bat --stop` / `flutter clean` / `flutter run -d emulator-5554` / `flutter build apk --release` commands.
5. **Gradle & Kotlin Daemon OOM Fix (Verified):**
   - `flutter run -d emulator-5554` initially crashed the Gradle daemon (`hs_err_pid11768.log`: native memory allocation failed with `-Xmx4096m` on 7 GB host RAM while emulator was running).
   - Tuned `android/gradle.properties` (`org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=UTF-8`, `kotlin.daemon.jvmargs=-Xmx1024m`, `org.gradle.workers.max=2`) and removed the crash log.
   - Verified `.\gradlew.bat assembleDebug` completed with `BUILD SUCCESSFUL in 2m 21s`.
6. **Flutter Knowledge Book & Standing Handoff Rules:**
   - Created `FLUTTER_UI_GUIDE.md` (Chapters 1–2: Project Anatomy, Widget Tree, Layout Primitives, Constraints rule).
   - Added `Agent Handoff & Standing Instructions` to `androidlog.md` so any future session knows to maintain both `androidlog.md` and `FLUTTER_UI_GUIDE.md` and teach concepts in chat.

### 2026-12-14 — Session 2: Phase 1 (Core Networking, Auth, Theme & Standalone Login)
1. **Architecture Decision:**
   - Decided to build `stockflow_ims` as a standalone modular Flutter app first (decoupled `core/auth` + `features/login`), making it easy to either keep standalone or integrate into `HEG` later.
   - Chosen built-in `ChangeNotifier` + `ListenableBuilder` for state management.
2. **Packages Added (`pubspec.yaml`):**
   - `http: ^1.2.2`, `shared_preferences: ^2.3.3` (`flutter pub get` succeeded).
3. **Files Created:**
   - `lib/core/config/api_config.dart` — Gateway & 5 microservice base URLs (`http://192.168.8.28:8080`).
   - `lib/core/models/api_response.dart` — `ApiResponse<T>`, `ApiErrorDetail`, `PageResult<T>`.
   - `lib/core/network/api_client.dart` — HTTP wrapper with `X-Emp-Code` / `X-Roles` headers, timeout, and `401/403/400/409/429` error mapping.
   - `lib/core/auth/auth_store.dart` — `ChangeNotifier` session store, `SharedPreferences` persistence (`ims_auth_session`), and role flags.
   - `lib/core/theme/app_theme.dart` — `ThemeStore` (`ims_theme`) + Light/Dark Material 3 "Paper Card" themes.
   - `lib/features/login/login_screen.dart` — Employee Code login form with validation, loading state, error banner, and theme toggle.
   - `lib/features/home/home_placeholder_screen.dart` — Temporary post-login screen verifying `empCode`, `roles`, and permission flags.
   - `lib/main.dart` — `StockFlowApp` bootstrapping `AuthStore` and `ThemeStore`.
   - `test/widget_test.dart` — Updated widget test with mocked `SharedPreferences`.
4. **Verification:**
   - `flutter analyze`: `No issues found!`


   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 3: Phase 2 (AppShell & Role-Scoped Dashboard)
1. **Login Connectivity Verified:**
   - User confirmed live login works from `Pixel_6a` (`emulator-5554`) against `http://192.168.8.28:8080/user-service/api/v1/auth/login`.
2. **Files Created / Updated:**
   - `lib/features/dashboard/models/dashboard_models.dart` — `DashboardSummary`, `DashboardAnalytics`, `CategoryValuationItem`, `TopUsedItem`, `LowStockItem`, `AuditLogItem`, `StockLedgerRow`, `ExpiringBatch`, `DashboardBundle`.
   - `lib/features/dashboard/data/dashboard_service.dart` — Parallel `Future.wait` loader for `/audit-service/api/v1/dashboard/summary`, `/dashboard/analytics`, and (for warehouse roles) `/inventory-service/api/v1/stock/ledger` + `/stock/expiring`.
   - `lib/shared/widgets/kpi_card.dart` — Paper-card KPI tile with `tabularFigures`.
   - `lib/shared/widgets/status_badge.dart` — Color-coded status pill badge.
   - `lib/shared/widgets/empty_state_view.dart` — Unified empty/error state with retry action.
   - `lib/features/dashboard/dashboard_screen.dart` — Role-scoped KPIs (`isDeptScopedOnly`, `isRequesterOnly`), category breakdown bars, low stock alerts, top used items, expiring batches, recent activity, and pull-to-refresh.
   - `lib/features/shell/app_shell.dart` — Role-filtered Material 3 `NavigationBar` + `NavigationDrawer` + theme toggle + sign-out confirmation dialog.
   - `lib/main.dart` — Switched authenticated home from `HomePlaceholderScreen` to `AppShell`.
3. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 4: Phase 3 (Material Requests & 2-Stage Approvals)
1. **Files Created / Updated:**
   - `lib/features/requests/models/request_models.dart` — `RequestSummary`, `RequestItemView`, `RequestHistoryView`, `RequestDetail`, `CatalogLookupItem`, `DepartmentLookup`.
   - `lib/features/requests/data/request_service.dart` — Endpoints for list, counts, detail, create, resubmit, HOD approve, Admin approve, reject, request modification, cancel, plus active items & departments lookups.
   - `lib/features/requests/requests_screen.dart` — Status filter chips with live counts (`ALL`, `PENDING_HOD`, `MODIFY`, `HOD_APPROVED`, `APPROVED`, `PARTIALLY_ISSUED`, `ISSUED`, `REJECTED`, `CANCELLED`), pull-to-refresh, "Load More" pagination, and New Request FAB.
   - `lib/features/requests/request_detail_screen.dart` — Detail view, editable `approvedQty` fields for approvers, 2-stage workflow actions (HOD Confirm, Admin Approve, Request Modification, Reject, Edit & Resubmit, Cancel), and workflow history timeline.
   - `lib/features/requests/request_form_screen.dart` — Dynamic multi-line item request form supporting both Create and `MODIFY` Resubmit modes.
   - `lib/features/shell/app_shell.dart` — Wired `RequestsScreen` into the `requests` tab/drawer destination.
   - **Background & Full-App Palette 04 Expansion:** Deepened `canvasDark`/`spotlightBgDeep` to `#1A1719` (Noir-Plum), warmed `paperDark`/`spotlightBg` to `#2B2528`/`#342C30`, added `brandPrimary` (`#907783`) card borders, upgraded Dashboard & Profile hero gradients to `#907783 → #4D4847 → #342C30`, and harmonized `WorkflowTracker` Request/HOD stations with Smoked Mauve (`#907783` / `#B59CA8`).   - **Eye-Friendly Glare Reduction:** Replaced `#EDEFEF`/`#FFFFFF` with `#D5BE99` (Champagne Sand) background and `#EFE9DE` (Soft Warm Oat) cards & `#E7DEC9` input fills, using `#5A463A` (Roasted Umber) for high-contrast secondary text.2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 6: Phase 5 (Item Master & Material Returns)
1. **Files Created / Updated:**
   - `lib/core/config/api_config.dart` — Verified `catalogServiceUrl` and `requestServiceUrl` endpoints.
   - `lib/core/theme/app_theme.dart` — Exposed `AppTheme.tabularFigures` constant list for consistent tabular numeral styling across lists and forms.
   - `lib/features/catalog/models/catalog_models.dart` — `CategoryItem`, `SubCategoryItem`, `UnitItem`, `VendorItem`, `CatalogItem`.
   - `lib/features/catalog/data/catalog_service.dart` — Endpoints for `GET/POST/PUT /items`, `PATCH /items/{id}/block`, plus lookups and quick-create for categories, sub-categories, units, and vendors.
   - `lib/features/catalog/catalog_screen.dart` — Searchable, paginated Item Master list with stock/min-level/cost/vendor badges, block/unblock toggle, and edit/create navigation.
   - `lib/features/catalog/catalog_item_form_screen.dart` — Create/Edit item form with cascading Category → Sub-Category dropdowns, inline Category/Sub-Category creation dialogs, and `IconButton.filledTonal` quick-add actions.
   - `lib/features/returns/models/return_models.dart` — `ReturnItemView`, `EligibleReturnItem`, `MaterialReturn`.
   - `lib/features/returns/data/return_service.dart` — Endpoints for `GET/POST /material-returns`, `/counts`, `/eligible-items`, and status transitions (`RECEIVED`, `APPROVED`, `CANCELLED`).
   - `lib/features/returns/returns_screen.dart` — Status-filtered, paginated Material Returns list with live counts and New Return FAB.
   - `lib/features/returns/return_detail_screen.dart` — Return detail view with line items and role-gated `Mark Received`, `Approve`, and `Cancel` actions.
   - `lib/features/returns/return_form_screen.dart` — Multi-line return creation (`DEPARTMENT_RETURN` / `SUPPLIER_RETURN`) with eligible-item lookup and batch selection (`StockInRecord.inDate`).
   - `lib/features/shell/app_shell.dart` — Wired `CatalogScreen` (`inventory`) and `ReturnsScreen` (`returns`) into the shell.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 7: Phase 6 (Audit Logs & Reports)
1. **Files Created / Updated:**
   - `lib/features/audit_logs/models/audit_models.dart` — `AuditLogEntry` with `oldValue` / `newValue` JSON diff support.
   - `lib/features/audit_logs/data/audit_service.dart` — `GET /audit-service/api/v1/audit-logs` with `fromDate`, `toDate`, `actionType`, `tableName`, `userId`, `recordId`, `page`, and `size` filters.
   - `lib/features/audit_logs/audit_logs_screen.dart` — Collapsible multi-criteria filter panel (date range pickers, action/table dropdowns, user/record ID inputs), paginated audit list, and `DraggableScrollableSheet` JSON diff inspector.
   - `lib/features/dashboard/models/dashboard_models.dart` — Added `MonthlyUsageItem` and `monthlyUsage` list to `DashboardAnalytics`.
   - `lib/features/reports/reports_screen.dart` — Parallel loader for Stock Ledger, Dashboard Analytics, and Department Master (resolving `Dept #<id>` fallback labels), `SegmentedButton` views (`Ledger`, `Usage`, `Monthly`), ledger search filter, and CSV clipboard export.
   - `lib/features/shell/app_shell.dart` — Wired `AuditLogsScreen` (`audit-logs`) and `ReportsScreen` (`reports`), completing all 9 target modules.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 8: Phase UI-1 (Design System, Paper Card Theme & Shared Widgets)
*Note: Login UI polish is intentionally flagged/on hold for later.*
1. **Files Created / Updated:**
   - `assets/images/heg-logo.png` & `pubspec.yaml` — Bundled `heg-logo.png` from web `public/` into Flutter assets.
   - `lib/core/theme/app_theme.dart` — Upgraded Light/Dark Material 3 themes with web "Paper Card" surfaces (`#FCFCFA` / `#131C2E`, `22px` radius, subtle layered shadows), spotlight/aura color tokens (`auraLime`, `auraSky`, `spotlightBg`, `spotlightPill`), `AppTheme.paperCardDecoration()`, and unified `AppBarTheme`, `NavigationBarThemeData`, `BottomSheetThemeData`, `DialogThemeData`, and `ChipThemeData`.
   - `lib/shared/widgets/count_badge.dart` — Pill `CountBadge` with `alert` and `onDark` variants.
   - `lib/shared/widgets/spotlight_tabs.dart` — Web-replicated `SpotlightTabs<T>` dark frosted pill bar with animated glowing active tab and optional counts.
   - `lib/shared/widgets/confirm_action_sheet.dart` — `showConfirmActionSheet()` modal bottom sheet with tone (`primary`, `warning`, `danger`), icon badge, and optional/required remarks field.
   - `lib/shared/widgets/smart_date_range_picker.dart` — `SmartDateRangeBar` with `Today`, `7 Days`, `30 Days`, `All Time` presets and custom From/To date pickers.


2. **Verification:**
   - `flutter pub get`: Succeeded
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 9: Phase UI-2 (AppShell Overhaul — Branded Topbar, Quick Search, Notification Bell & Dark Sidebar Drawer)
1. **Files Created / Updated:**
   - `lib/features/shell/data/shell_notification_service.dart` — Role-scoped workflow notification poller (`PENDING_HOD`, `HOD_APPROVED`, `APPROVED` Stock OUT, `SUBMITTED` returns, `MODIFY` requests) with `SharedPreferences` (`ims_dismissed_notifs`) dismissal persistence.
   - `lib/features/shell/app_shell.dart` — Replicated web shell ergonomics for mobile:
     - Branded `AppBar` with `heg-logo.png`, Quick Jump search bottom sheet, Workflow Notification Bell with `CountBadge`, and theme toggle.
     - Dark slate-navy gradient `Drawer` (`AppTheme.spotlightBg` → `AppTheme.spotlightBgDeep`) with `heg-logo.png` badge, perforated dot strip, user identity/role pill, active indicator dots, and `showConfirmActionSheet` logout confirmation.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 10: Phase UI-3 (Dashboard Overview — Donut Chart, Spotlight KPIs, Ledger & 10s Auto-Refresh)
1. **Files Created / Updated:**
   - `lib/features/dashboard/widgets/category_donut_chart.dart` — Interactive `CustomPainter` Donut Chart (`CategoryDonutChart`) with tappable slices/legend items, 2-decimal percentages, and dynamic center readout.
   - `lib/shared/widgets/kpi_card.dart` — Added subtle top-right radial spotlight glow and mini-wave indicator bar matching web `.stat-card`.
   - `lib/features/dashboard/dashboard_screen.dart` — Added 10s silent auto-refresh (`Timer.periodic`), replaced linear category bars with `CategoryDonutChart`, added `Current Stock Ledger` summary panel (warehouse mode), and upgraded all panel headers with colored dots, `CountBadge`s, and `View All →` deep links.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 11: Phase UI-4 (Section 3: Item Master / Inventory Parity)
1. **Files Updated:**
   - `lib/features/catalog/catalog_screen.dart` — Added `SpotlightTabs` (`ALL`, `ACTIVE`, `INACTIVE`, `BLOCKED`, `LOW_STOCK`, `OUT_OF_STOCK`) with live counts, Category/Sub-Category/Unit/`In Stock Only` filter sheet, stock-health progress bar on cards, tap-to-open Detail & Barcode/QR preview bottom sheet with copy, CSV clipboard export, and `showConfirmActionSheet` block/unblock confirmation.
   - `lib/features/catalog/catalog_item_form_screen.dart` — Added optimistic-locking (`409 CONCURRENT_MODIFICATION`) detection with an inline `Refresh Item` button that fetches the latest item & `version`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 12: Phase UI-5 (Sections 4 & 5: Stock IN & Stock OUT Parity)
1. **Files Updated:**
   - `lib/features/inventory_ops/stock_in_screen.dart` — Added Batch QR Print Preview modal bottom sheet (with copy & `Mark Printed` action) and CSV clipboard export.
   - `lib/features/inventory_ops/stock_in_form_screen.dart` — Added live `Grand Total (₹)` summary card and double-submit guard (`if (_isSubmitting) return;`).
   - `lib/features/inventory_ops/stock_out_screen.dart` — Added CSV clipboard export and record count header.
   - `lib/features/inventory_ops/stock_out_form_screen.dart` — Added `SpotlightTabs` (`All`, `Approved`, `Partial`) with live counts, `initialRequestId` deep-link support, `Avail: X • Req Rem: Y` & red `Out of Stock (0) — remove row` hints, readonly batch `Rate` & `Line Total`, and quantity-vs-batch validation.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 13: Phase UI-6 (Section 6: Material Requests & WorkflowTracker)
1. **Files Created / Updated:**
   - `lib/features/requests/widgets/workflow_tracker.dart` — Web-replicated `WorkflowTracker` widget with 4-station journey strip (`Request → HOD → Admin → Dispatch`) and glowing vertical history timeline (`EMP-<code> · <name>`, `StatusBadge`, remarks, timestamps).
   - `lib/features/requests/requests_screen.dart` — Replaced plain `FilterChip` bar with `SpotlightTabs` + live status counts and added CSV clipboard export.
   - `lib/features/requests/request_detail_screen.dart` — Replaced plain history list with `WorkflowTracker`, migrated Reject / Request Modification / Cancel dialogs to `showConfirmActionSheet`, and added `Issue in Stock OUT` button deep-linking to `StockOutFormScreen(initialRequestId)`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 14: Phase UI-7 (Sections 7, 8 & 9: Material Returns, Audit Logs & Reports Parity)
1. **Files Updated:**
   - `lib/features/returns/returns_screen.dart` — Upgraded status filters to `SpotlightTabs` with live counts & alert badges, and added CSV clipboard export.
   - `lib/features/returns/return_detail_screen.dart` — Added 3-stage return workflow stepper (`Submitted → HOD Received → Admin Approved`) and migrated status confirmation dialogs to `showConfirmActionSheet`.
   - `lib/features/audit_logs/audit_logs_screen.dart` — Integrated `SmartDateRangeBar` (`Today`, `7 Days`, `30 Days`, `All Time` + custom pickers) and added CSV clipboard export.
   - `lib/features/reports/reports_screen.dart` — Upgraded `SegmentedButton` to `SpotlightTabs` (`Ledger`, `Usage`, `Monthly`) with live item counts.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 15: Lock Material Request Identity Fields to Logged-In User
1. **Files Updated:**
   - `lib/features/requests/request_form_screen.dart` — Replaced the editable `Department` dropdown with read-only locked identity cards (`Requested By` `EMP-<code> · <name>`, auto-resolved `Department`, and `Request Date`), added required validation on `Purpose / Notes *`, and added a double-submit guard.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-15 — Session 16: 3D UI/UX Design Specification Overhaul
1. **Files Created / Updated:**
   - `lib/core/theme/app_theme.dart` — Applied the `StockFlow_3D_Mobile_UI_Design_Specification.md` palette (Deep Navy `#102B55`, Midnight `#071A36`, Royal Blue `#155EEF`, Electric Blue `#2F80FF`, Teal `#14B8A6`, Amber `#F59E0B`, Alert Red `#F43F5E`, Mist `#F3F6FC`, White `#FFFFFF`), upgraded `AppBarTheme` to Deep Navy (`spotlightBg`) with white typography/icons, and added `ThemeMode.system` / `Light` / `Dark` support via `ThemeStore.setMode()`.
   - `lib/shared/widgets/stockflow_3d_cube.dart` — Built `StockFlow3dCube` isometric 3D `CustomPainter` with gentle idle float (respecting `MediaQuery.disableAnimationsOf(context)`).
   - `lib/main.dart` — Upgraded `_SplashScreen` with Deep Navy → Midnight gradient, centered `StockFlow3dCube`, HEG branding, and progress bar.
   - `lib/shared/widgets/empty_state_view.dart` — Added dimensional layered icon stage.
   - `lib/features/settings/settings_screen.dart` — Added Screen 18 (`SettingsScreen`) with employee identity card, `System` / `Light` / `Dark` theme selector, About StockFlow, and Logout.
   - `lib/features/shell/app_shell.dart` — Integrated `StockFlow3dCube` into the Drawer brand header, wired `SettingsScreen`, and upgraded the bottom navigation to a 5-slot layout (`Home`, `Inventory`, center elevated 3D Royal Blue Quick Action button, `Reports`, `More` drawer trigger).
   - `lib/features/dashboard/dashboard_screen.dart` — Upgraded welcome banner to a compact 3D Deep Navy → Royal Blue hero card with `StockFlow3dCube` and added a role-gated `Quick Actions` row (`Stock IN`, `Stock OUT`, `Request`, `Returns`) below the KPI grid.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 5: Phase 4 (Stock IN & Stock OUT FIFO)
1. **Files Created / Updated:**
   - `lib/features/inventory_ops/models/inventory_models.dart` — `StockInRecord`, `StockOutRecord`, `VendorLookup`.
   - `lib/features/inventory_ops/data/inventory_service.dart` — Endpoints for `GET/POST /stock-in`, `PATCH /stock-in/{id}/qr-printed`, `GET /stock-in/available`, `GET/POST /stock-out`, and `GET /vendors`.
   - `lib/features/inventory_ops/stock_in_screen.dart` — Received batches list with remaining qty, QR badge, and one-tap "Mark QR Printed".
   - `lib/features/inventory_ops/stock_in_form_screen.dart` — Multi-line Receive Stock form with vendor dropdown, receipt date picker, and optional expiry date picker.
   - `lib/features/inventory_ops/stock_out_screen.dart` — Issued stock history list with Issue Stock FAB.
   - `lib/features/inventory_ops/stock_out_form_screen.dart` — Approved/partially-issued request picker with parallel FIFO batch lookup (`/stock-in/available`) and oldest-batch auto-selection.
   - `lib/features/shell/app_shell.dart` — Wired `StockInScreen` and `StockOutScreen`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 6: Phase 5 (Item Master & Material Returns)
1. **Files Created / Updated:**
   - `lib/core/config/api_config.dart` — Verified `catalogServiceUrl` and `requestServiceUrl` endpoints.
   - `lib/core/theme/app_theme.dart` — Exposed `AppTheme.tabularFigures` constant list for consistent tabular numeral styling across lists and forms.
   - `lib/features/catalog/models/catalog_models.dart` — `CategoryItem`, `SubCategoryItem`, `UnitItem`, `VendorItem`, `CatalogItem`.
   - `lib/features/catalog/data/catalog_service.dart` — Endpoints for `GET/POST/PUT /items`, `PATCH /items/{id}/block`, plus lookups and quick-create for categories, sub-categories, units, and vendors.
   - `lib/features/catalog/catalog_screen.dart` — Searchable, paginated Item Master list with stock/min-level/cost/vendor badges, block/unblock toggle, and edit/create navigation.
   - `lib/features/catalog/catalog_item_form_screen.dart` — Create/Edit item form with cascading Category → Sub-Category dropdowns, inline Category/Sub-Category creation dialogs, and `IconButton.filledTonal` quick-add actions.
   - `lib/features/returns/models/return_models.dart` — `ReturnItemView`, `EligibleReturnItem`, `MaterialReturn`.
   - `lib/features/returns/data/return_service.dart` — Endpoints for `GET/POST /material-returns`, `/counts`, `/eligible-items`, and status transitions (`RECEIVED`, `APPROVED`, `CANCELLED`).
   - `lib/features/returns/returns_screen.dart` — Status-filtered, paginated Material Returns list with live counts and New Return FAB.
   - `lib/features/returns/return_detail_screen.dart` — Return detail view with line items and role-gated `Mark Received`, `Approve`, and `Cancel` actions.
   - `lib/features/returns/return_form_screen.dart` — Multi-line return creation (`DEPARTMENT_RETURN` / `SUPPLIER_RETURN`) with eligible-item lookup and batch selection (`StockInRecord.inDate`).
   - `lib/features/shell/app_shell.dart` — Wired `CatalogScreen` (`inventory`) and `ReturnsScreen` (`returns`) into the shell.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 7: Phase 6 (Audit Logs & Reports)
1. **Files Created / Updated:**
   - `lib/features/audit_logs/models/audit_models.dart` — `AuditLogEntry` with `oldValue` / `newValue` JSON diff support.
   - `lib/features/audit_logs/data/audit_service.dart` — `GET /audit-service/api/v1/audit-logs` with `fromDate`, `toDate`, `actionType`, `tableName`, `userId`, `recordId`, `page`, and `size` filters.
   - `lib/features/audit_logs/audit_logs_screen.dart` — Collapsible multi-criteria filter panel (date range pickers, action/table dropdowns, user/record ID inputs), paginated audit list, and `DraggableScrollableSheet` JSON diff inspector.
   - `lib/features/dashboard/models/dashboard_models.dart` — Added `MonthlyUsageItem` and `monthlyUsage` list to `DashboardAnalytics`.
   - `lib/features/reports/reports_screen.dart` — Parallel loader for Stock Ledger, Dashboard Analytics, and Department Master (resolving `Dept #<id>` fallback labels), `SegmentedButton` views (`Ledger`, `Usage`, `Monthly`), ledger search filter, and CSV clipboard export.
   - `lib/features/shell/app_shell.dart` — Wired `AuditLogsScreen` (`audit-logs`) and `ReportsScreen` (`reports`), completing all 9 target modules.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 8: Phase UI-1 (Design System, Paper Card Theme & Shared Widgets)
*Note: Login UI polish is intentionally flagged/on hold for later.*
1. **Files Created / Updated:**
   - `assets/images/heg-logo.png` & `pubspec.yaml` — Bundled `heg-logo.png` from web `public/` into Flutter assets.
   - `lib/core/theme/app_theme.dart` — Upgraded Light/Dark Material 3 themes with web "Paper Card" surfaces (`#FCFCFA` / `#131C2E`, `22px` radius, subtle layered shadows), spotlight/aura color tokens (`auraLime`, `auraSky`, `spotlightBg`, `spotlightPill`), `AppTheme.paperCardDecoration()`, and unified `AppBarTheme`, `NavigationBarThemeData`, `BottomSheetThemeData`, `DialogThemeData`, and `ChipThemeData`.
   - `lib/shared/widgets/count_badge.dart` — Pill `CountBadge` with `alert` and `onDark` variants.
   - `lib/shared/widgets/spotlight_tabs.dart` — Web-replicated `SpotlightTabs<T>` dark frosted pill bar with animated glowing active tab and optional counts.
   - `lib/shared/widgets/confirm_action_sheet.dart` — `showConfirmActionSheet()` modal bottom sheet with tone (`primary`, `warning`, `danger`), icon badge, and optional/required remarks field.
   - `lib/shared/widgets/smart_date_range_picker.dart` — `SmartDateRangeBar` with `Today`, `7 Days`, `30 Days`, `All Time` presets and custom From/To date pickers.


2. **Verification:**
   - `flutter pub get`: Succeeded
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 9: Phase UI-2 (AppShell Overhaul — Branded Topbar, Quick Search, Notification Bell & Dark Sidebar Drawer)
1. **Files Created / Updated:**
   - `lib/features/shell/data/shell_notification_service.dart` — Role-scoped workflow notification poller (`PENDING_HOD`, `HOD_APPROVED`, `APPROVED` Stock OUT, `SUBMITTED` returns, `MODIFY` requests) with `SharedPreferences` (`ims_dismissed_notifs`) dismissal persistence.
   - `lib/features/shell/app_shell.dart` — Replicated web shell ergonomics for mobile:
     - Branded `AppBar` with `heg-logo.png`, Quick Jump search bottom sheet, Workflow Notification Bell with `CountBadge`, and theme toggle.
     - Dark slate-navy gradient `Drawer` (`AppTheme.spotlightBg` → `AppTheme.spotlightBgDeep`) with `heg-logo.png` badge, perforated dot strip, user identity/role pill, active indicator dots, and `showConfirmActionSheet` logout confirmation.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 10: Phase UI-3 (Dashboard Overview — Donut Chart, Spotlight KPIs, Ledger & 10s Auto-Refresh)
1. **Files Created / Updated:**
   - `lib/features/dashboard/widgets/category_donut_chart.dart` — Interactive `CustomPainter` Donut Chart (`CategoryDonutChart`) with tappable slices/legend items, 2-decimal percentages, and dynamic center readout.
   - `lib/shared/widgets/kpi_card.dart` — Added subtle top-right radial spotlight glow and mini-wave indicator bar matching web `.stat-card`.
   - `lib/features/dashboard/dashboard_screen.dart` — Added 10s silent auto-refresh (`Timer.periodic`), replaced linear category bars with `CategoryDonutChart`, added `Current Stock Ledger` summary panel (warehouse mode), and upgraded all panel headers with colored dots, `CountBadge`s, and `View All →` deep links.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 11: Phase UI-4 (Section 3: Item Master / Inventory Parity)
1. **Files Updated:**
   - `lib/features/catalog/catalog_screen.dart` — Added `SpotlightTabs` (`ALL`, `ACTIVE`, `INACTIVE`, `BLOCKED`, `LOW_STOCK`, `OUT_OF_STOCK`) with live counts, Category/Sub-Category/Unit/`In Stock Only` filter sheet, stock-health progress bar on cards, tap-to-open Detail & Barcode/QR preview bottom sheet with copy, CSV clipboard export, and `showConfirmActionSheet` block/unblock confirmation.
   - `lib/features/catalog/catalog_item_form_screen.dart` — Added optimistic-locking (`409 CONCURRENT_MODIFICATION`) detection with an inline `Refresh Item` button that fetches the latest item & `version`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 12: Phase UI-5 (Sections 4 & 5: Stock IN & Stock OUT Parity)
1. **Files Updated:**
   - `lib/features/inventory_ops/stock_in_screen.dart` — Added Batch QR Print Preview modal bottom sheet (with copy & `Mark Printed` action) and CSV clipboard export.
   - `lib/features/inventory_ops/stock_in_form_screen.dart` — Added live `Grand Total (₹)` summary card and double-submit guard (`if (_isSubmitting) return;`).
   - `lib/features/inventory_ops/stock_out_screen.dart` — Added CSV clipboard export and record count header.
   - `lib/features/inventory_ops/stock_out_form_screen.dart` — Added `SpotlightTabs` (`All`, `Approved`, `Partial`) with live counts, `initialRequestId` deep-link support, `Avail: X • Req Rem: Y` & red `Out of Stock (0) — remove row` hints, readonly batch `Rate` & `Line Total`, and quantity-vs-batch validation.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 13: Phase UI-6 (Section 6: Material Requests & WorkflowTracker)
1. **Files Created / Updated:**
   - `lib/features/requests/widgets/workflow_tracker.dart` — Web-replicated `WorkflowTracker` widget with 4-station journey strip (`Request → HOD → Admin → Dispatch`) and glowing vertical history timeline (`EMP-<code> · <name>`, `StatusBadge`, remarks, timestamps).
   - `lib/features/requests/requests_screen.dart` — Replaced plain `FilterChip` bar with `SpotlightTabs` + live status counts and added CSV clipboard export.
   - `lib/features/requests/request_detail_screen.dart` — Replaced plain history list with `WorkflowTracker`, migrated Reject / Request Modification / Cancel dialogs to `showConfirmActionSheet`, and added `Issue in Stock OUT` button deep-linking to `StockOutFormScreen(initialRequestId)`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 14: Phase UI-7 (Sections 7, 8 & 9: Material Returns, Audit Logs & Reports Parity)
1. **Files Updated:**
   - `lib/features/returns/returns_screen.dart` — Upgraded status filters to `SpotlightTabs` with live counts & alert badges, and added CSV clipboard export.
   - `lib/features/returns/return_detail_screen.dart` — Added 3-stage return workflow stepper (`Submitted → HOD Received → Admin Approved`) and migrated status confirmation dialogs to `showConfirmActionSheet`.
   - `lib/features/audit_logs/audit_logs_screen.dart` — Integrated `SmartDateRangeBar` (`Today`, `7 Days`, `30 Days`, `All Time` + custom pickers) and added CSV clipboard export.
   - `lib/features/reports/reports_screen.dart` — Upgraded `SegmentedButton` to `SpotlightTabs` (`Ledger`, `Usage`, `Monthly`) with live item counts.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-14 — Session 15: Lock Material Request Identity Fields to Logged-In User
1. **Files Updated:**
   - `lib/features/requests/request_form_screen.dart` — Replaced the editable `Department` dropdown with read-only locked identity cards (`Requested By` `EMP-<code> · <name>`, auto-resolved `Department`, and `Request Date`), added required validation on `Purpose / Notes *`, and added a double-submit guard.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-15 — Session 16: 3D UI/UX Design Specification Overhaul
1. **Files Created / Updated:**
   - `lib/core/theme/app_theme.dart` — Applied the `StockFlow_3D_Mobile_UI_Design_Specification.md` palette (Deep Navy `#102B55`, Midnight `#071A36`, Royal Blue `#155EEF`, Electric Blue `#2F80FF`, Teal `#14B8A6`, Amber `#F59E0B`, Alert Red `#F43F5E`, Mist `#F3F6FC`, White `#FFFFFF`), upgraded `AppBarTheme` to Deep Navy (`spotlightBg`) with white typography/icons, and added `ThemeMode.system` / `Light` / `Dark` support via `ThemeStore.setMode()`.
   - `lib/shared/widgets/stockflow_3d_cube.dart` — Built `StockFlow3dCube` isometric 3D `CustomPainter` with gentle idle float (respecting `MediaQuery.disableAnimationsOf(context)`).
   - `lib/main.dart` — Upgraded `_SplashScreen` with Deep Navy → Midnight gradient, centered `StockFlow3dCube`, HEG branding, and progress bar.
   - `lib/shared/widgets/empty_state_view.dart` — Added dimensional layered icon stage.
   - `lib/features/settings/settings_screen.dart` — Added Screen 18 (`SettingsScreen`) with employee identity card, `System` / `Light` / `Dark` theme selector, About StockFlow, and Logout.
   - `lib/features/shell/app_shell.dart` — Integrated `StockFlow3dCube` into the Drawer brand header, wired `SettingsScreen`, and upgraded the bottom navigation to a 5-slot layout (`Home`, `Inventory`, center elevated 3D Royal Blue Quick Action button, `Reports`, `More` drawer trigger).
   - `lib/features/dashboard/dashboard_screen.dart` — Upgraded welcome banner to a compact 3D Deep Navy → Royal Blue hero card with `StockFlow3dCube` and added a role-gated `Quick Actions` row (`Stock IN`, `Stock OUT`, `Request`, `Returns`) below the KPI grid.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter test`: `All tests passed!` (1/1)


### 2026-12-15 — Session 17: 9:16 3D Liquid Glass Login, Brand Icons, Phases 1–4 & Launcher Icon
1. **Files Created / Updated:**
   - `assets/images/heg.png`, `assets/images/heg logo.jpg`, `pubspec.yaml` — Registered full-screen 9:16 HEG facility backdrop and rounded-square `heg logo.jpg` brand icon.
   - `lib/features/login/login_screen.dart` — Redesigned Login with `_HegFullscreen3dBackdrop` (9:16 `Matrix4` 3D perspective motion + Ken Burns zoom + drag-to-tilt parallax, `cacheWidth: 1080`), a black-tinted liquid glass Sign-In card (`ClipRRect` + `BackdropFilter` blur), and `heg logo.jpg` footer branding.
   - `lib/shared/widgets/stockflow_3d_cube.dart`, `lib/main.dart`, `lib/features/shell/app_shell.dart` — Replaced `heg-logo.png` and the blue 3D cube mark across Splash, Login, Dashboard, Drawer, AppBar, and Settings with `heg logo.jpg`.
   - `lib/shared/widgets/stockflow_loading_skeleton.dart`, `lib/shared/widgets/stockflow_section_header.dart`, `lib/shared/widgets/kpi_card.dart` — Added `StockFlowLoadingSkeleton` / `StockFlowListSkeleton`, `StockFlowSectionHeader`, `AnimatedScale` tap feedback, and fixed a 17px compact-width `RenderFlex` overflow on `KpiCard`.
   - `lib/features/catalog/catalog_screen.dart` — Upgraded `_showItemDetailSheet` with a radial-glow stage and deterministic 21×21 `_ItemQrMatrix` preview; migrated loading state to `StockFlowListSkeleton`.
   - `lib/features/inventory_ops/models/inventory_models.dart`, `lib/features/inventory_ops/data/inventory_service.dart`, `lib/features/inventory_ops/stock_in_screen.dart`, `lib/shared/widgets/status_badge.dart` — Added `batchStatus` (`ACTIVE | EXPIRED | DEPLETED`), `expiredQty`, `Reconcile Expired` (`POST /stock-in/reconcile-expired`), and updated CSV export.
   - `lib/features/audit_logs/audit_logs_screen.dart`, `lib/features/dashboard/models/dashboard_models.dart`, `lib/features/reports/reports_screen.dart` — Added `BATCH_EXPIRED` filter, `Expired` column in Stock Ledger, and **Expired & Quarantined Batches** tab + CSV export.
   - `android/build.gradle.kts`, `lib/core/theme/app_theme.dart` — Added `google()` and `mavenCentral()` under `allprojects { repositories { ... } }` and changed `filledButtonTheme` `minimumSize` from `Size.fromHeight(48)` to `Size(64, 48)` to prevent `BoxConstraints forces an infinite width` inside `Row`s.
   - `android/app/src/main/res/mipmap-*/ic_launcher.png`, `drawable-*/ic_launcher_foreground.png`, `mipmap-anydpi-v26/ic_launcher.xml`, `values/colors.xml` — Replaced the default Flutter launcher icon with resized variants of `assets/images/icon.png` (`4%` inset over `#F3F6FC`).


2. **Verification:**
   - `flutter analyze`: `No issues found!`




   - `flutter run -d emulator-5554`: Built, installed, and verified live on Android 16 (`emulator-5554`).


### 2026-12-15 — Session 18: Palette 01 Trial — Warm Charcoal & Marigold
1. **Files Created / Updated:**
   - `COLOR_PALETTES.md` — Created dedicated palette comparison document starting with **Palette 01 — Warm Charcoal & Marigold** (`#FDFDFD`, `#E8E8E7`, `#F1C183`, `#BAC0BE`, `#F6A242`, `#3C3D48`).
   - `lib/core/theme/app_theme.dart` — Applied the 60-30-10 Warm Charcoal & Marigold mapping across Light & Dark themes (`#E8E8E7` Warm Stone canvas, `#FDFDFD` Alabaster cards, `#3C3D48` Charcoal Graphite headers, `#F6A242` Marigold primary with `#1E1F26` `onBrandPrimary` ink for WCAG contrast, `#F1C183` Soft Apricot accent, `#BAC0BE` Pewter borders).
   - `lib/features/dashboard/dashboard_screen.dart`, `lib/shared/widgets/spotlight_tabs.dart`, `lib/features/shell/app_shell.dart` — Aligned Dashboard hero gradient, SpotlightTabs active pill, and center Quick Action button icon contrast (`onBrandPrimary`). Login screen (`login_screen.dart`) intentionally left untouched.
   - **Night Mode Contrast Audit & Fixes:** Set explicit `onSurface` (`#FDFDFD`), `onSurfaceVariant` (`#BAC0BE`), `surfaceContainer*`, `dividerTheme`, `snackBarTheme`, `chipTheme`, `inputDecorationTheme`, `outlinedButtonTheme`, and `textButtonTheme` in `AppTheme.dark()`; fixed `_NavSlot` active/inactive colors in `app_shell.dart`, `CountBadge` auto-dark detection in `count_badge.dart`, and Charcoal skeleton colors in `stockflow_loading_skeleton.dart`.
   - **Filter Bar Redesign (`lib/shared/widgets/spotlight_tabs.dart`):** Replaced the clipped dark capsule bar with a tactile elevated pill-chip `ListView` using Marigold-to-Apricot selected pills (`#1E1F26` ink) and Day/Night-adaptive unselected chips (`#FDFDFD` / `#32333D`) so labels never clip.
   - **Margin-Inspired UI Patterns (Synced to Palette 01):**
     - `lib/shared/widgets/stockflow_spline_chart.dart` — Built `StockFlowSplineChart` with Catmull-Rom cubic Bezier smoothing, gradient area fill, dashed vertical marker guide, double-ring active dot, and interactive tap/drag floating tooltip pill.
     - `lib/features/dashboard/dashboard_screen.dart` & `lib/features/reports/reports_screen.dart` — Integrated `StockFlowSplineChart` for monthly consumption trends (with `Qty | ₹` toggle in Reports).
     - `lib/features/requests/widgets/workflow_tracker.dart` — Added a 4-segment proportional milestone progress bar below the journey strip.
     - `lib/features/shell/app_shell.dart` — Upgraded the bottom navigation bar to a floating rounded-pill dock (`radius 28`).
    - `lib/features/requests/widgets/workflow_tracker.dart` & `lib/features/requests/request_detail_screen.dart` — Synced `WorkflowTracker` to the exact web stage/icon color palette (`#1D4ED8` Submitted, `#4338CA` HOD, `#15803D` Approved, `#10B981` Issued, `#EF4444` Rejected) with a single lightweight GPU-composited sonar ring on the active terminal node, formatted timestamps (`dd-MM-yyyy · HH:mm`) inside `Expanded`, added `SELECTED BATCH` pill + glowing `ISSUED` card, resolved `CatalogItem` (`itemCode · itemName`) and `Batch #id` on Request Detail, and added `Approved By`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`




### 2026-12-16 — Session 26: Web UI Parity Sync (`Dispatch`, Auto-Expiry Reconciliation & Trace Modal)
1. **Terminology Alignment (`Stock OUT` → `Dispatch`):**
   - Updated user-facing navigation, quick actions, notification badges, item block prompt, and request detail CTA (`Dispatch →`) across `app_shell.dart`, `dashboard_screen.dart`, `catalog_screen.dart`, `request_detail_screen.dart`, `shell_notification_service.dart`, and `stock_out_form_screen.dart`.
2. **Dashboard Periodic Expired-Batch Reconciliation (`dashboard_screen.dart`):**
   - Added `_maybeAutoReconcileExpired()` for `ADMIN`, `STOREKEEPER`, and `AUDITOR` on init and every 15 minutes, throttled via `SharedPreferences` (`ims_last_expiry_reconcile_ts`), silently calling `POST /inventory-service/api/v1/stock-in/reconcile-expired`.
3. **Dispatch Records & Trace Modal (`stock_out_screen.dart`):**
   - Upgraded from a flat list to **Dispatch Records**:
     - **4 KPI Cards:** `Requests Dispatched`, `Total Units Issued`, `Total Issued Value`, `Source Batches Used`.
     - **Scalable Filter Bar:** Search (`Item, Batch ID / QR, Invoice`), `Request ID`, `Emp Code`, `Out Date Range`, and `Clear`.
     - **Request-Grouped Ledger:** Grouped by `Request ID` (without Dispatch ID), showing combined `Item + Batch + Qty` rows, `Out Date`, `Issued By`, totals, and CSV export (`Export CSV`).
     - **3-Section Trace Modal (`_DispatchTraceSheet`):** `1. Stock Issued Details`, `2. Dispatched Items & Stock IN Batch Details` (Batch QR, Status, Received/Expiry Dates, Vendor, Invoice, Received/Remaining/Expired Qtys), and `3. Request #<id> & Approval History` (`WorkflowTracker`).

### 2026-12-16 — Session 25: Palette 06 — Financial Analysis Team Meeting (Balanced Authority & Warmth)
1. **Color Palette Update (`Palette 06`):**
   - Applied Octet Design's *Serious / Professional — Financial Analysis Team Meeting (Balanced Authority & Warmth)* palette (`#EBECE8`, `#BEB8B0`, `#978978`, `#6D5D46`, `#2D2A2A`, `#07090F`) across `lib/core/theme/app_theme.dart`:
     - Soft low-glare `#BEB8B0` (Silver Cloud) scaffold background paired with `#EBECE8` (Dashing) cards and `#E2E0DB` input fills.
     - `#07090F` (Narwhal Grey) & `#2D2A2A` (Shoe Wax) for AppBar, Drawer, hero banner gradients, and high-contrast ink.
     - `#6D5D46` (Mexican Chocolate) for primary CTAs, FAB, active spotlight pills, and spline curve with `#EBECE8` ink, plus `#978978` (Curio Brown) for secondary accents and borders.
   - Harmonized `lib/features/dashboard/widgets/category_donut_chart.dart` slice colors and `lib/shared/widgets/stockflow_loading_skeleton.dart` shimmer tones (`#B3ADA5` -> `#D8D5CF`).
   - Logged Palette 06 as Active in `COLOR_PALETTES.md` (archived Palette 05).
   - Login screen (`lib/features/login/login_screen.dart`) remains untouched.

### 2026-12-16 — Session 24: Palette 05 (Espresso, Champagne Sand & Alabaster)
1. **Files Updated:**
   - `lib/core/theme/app_theme.dart` & `lib/main.dart` — Applied **Palette 05** (`#EDEFEF` Alabaster Mist background, `#FFFFFF` crisp cards with `#D5BE99` Champagne Sand borders, `#1E1814` Deep Espresso AppBar/Drawer/ink, `#5A463A` Roasted Umber hero depth, `#BB8D55` Burnished Gold primary controls, `#7F776F` Warm Stone metadata).
   - `lib/features/dashboard/dashboard_screen.dart`, `lib/features/profile/profile_screen.dart`, `lib/features/dashboard/widgets/category_donut_chart.dart`, `lib/shared/widgets/stockflow_loading_skeleton.dart` — Updated hero gradients (`#1E1814 → #5A463A`), harmonized donut slices, and alabaster shimmer tones.
   - `COLOR_PALETTES.md` — Documented **Palette 05 — Espresso, Champagne Sand & Alabaster** as active.

2. **Verification:**
   - `flutter analyze`: `No issues found!`


### 2026-12-16 — Session 23: Palette 04 (Smoked Mauve & Slate Noir)
1. **Files Updated:**
   - `lib/core/theme/app_theme.dart`, `lib/features/dashboard/dashboard_screen.dart`, `lib/features/profile/profile_screen.dart`, `lib/features/dashboard/widgets/category_donut_chart.dart`, `lib/shared/widgets/stockflow_loading_skeleton.dart` — Applied **Palette 04** (`#1D1C1D` Noir Charcoal canvas, `#2A2829` / `#2E2B2C` smoked slate cards & bars, `#4D4847` Espresso Taupe hero & borders, `#5C5A59` / `#6D6A6B` graphite/pewter containers, `#907783` Smoked Mauve primary with `#F6F6F6` Porcelain White `onBrandPrimary` ink).
   - `COLOR_PALETTES.md` — Documented **Palette 04 — Smoked Mauve & Slate Noir** as the active Dark-First Main Theme.


2. **Verification:**
   - `flutter analyze`: `No issues found!`


### 2026-12-16 — Session 22: Fix Dialog/Sheet `TextEditingController` Dispose Race
1. **Files Updated:**
   - `lib/features/requests/request_detail_screen.dart`, `lib/features/catalog/catalog_item_form_screen.dart`, `lib/shared/widgets/confirm_action_sheet.dart` — Deferred `controller.dispose()` by 400 ms after `showDialog` / `showModalBottomSheet` resolves so closing route animations never rebuild a `TextField` against an already-disposed `TextEditingController`.


2. **Verification:**
   - `flutter analyze`: `No issues found!`


### 2026-12-15 — Session 21: Employee Profile Section & Avatar DP Picker
1. **Files Created / Updated:**
   - `pubspec.yaml` — Registered `assets/avtaar/avatar_1.jpg` and `assets/avtaar/avatar_3.jpg`.
   - `lib/core/auth/auth_store.dart` — Added `availableAvatars`, `avatarAsset`, and `setAvatar(String?)` persisted per employee in `SharedPreferences` (`ims_avatar_<empCode>`).
   - `lib/features/profile/profile_screen.dart` — Created `ProfileScreen` displaying Employee Name, Employee Code (`EMP-<empCode>`), Department, Assigned Roles, and an interactive Avatar DP selector (plus reset to default HEG badge).
   - `lib/features/dashboard/dashboard_screen.dart` — Made the `Hello, <name>` hero banner tappable to redirect to `ProfileScreen` and replaced `StockFlow3dCube` with the user's chosen avatar DP when set.
   - `lib/features/shell/app_shell.dart` — Registered the `profile` destination and made the Drawer's user identity card tappable to open Profile (displaying the chosen avatar DP).


2. **Verification:**
   - `flutter analyze`: `No issues found!`


### 2026-12-15 — Session 20: Palette 03 (Sage Graphite & Mint Mist)
1. **Files Updated:**
   - `lib/core/theme/app_theme.dart` & `lib/shared/widgets/stockflow_loading_skeleton.dart` — Applied **Palette 03** (`#121212` Carbon Black canvas, `#2D2E2B` Olive Charcoal cards/bars, `#50605A` Deep Pine Slate borders, `#81938A` Muted Sage secondary accent, `#B9CABE` Mint Mist primary with `#121212` `onBrandPrimary` ink, `#EBF1ED` Frosted Ice White text).
   - `COLOR_PALETTES.md` — Documented **Palette 03 — Sage Graphite & Mint Mist** as the active Dark-First Main Theme.


2. **Verification:**
   - `flutter analyze`: `No issues found!`


### 2026-12-15 — Session 19: Dark-First Main Theme & Palette 02 (Obsidian, Glacier Steel & Warm Umber)
1. **Files Updated:**
   - `lib/core/theme/app_theme.dart` & `lib/main.dart` — Locked the app to **Dark Mode (`ThemeMode.dark`, `AppTheme.dark()`)** as the single main theme and applied **Palette 02** (`#131212` Obsidian Black canvas, `#1D1B1A` elevated cards, `#68513F` Deep Umber outlines, `#9BB3BE` Glacier Steel primary, `#A5967C` Warm Sand accent, `#D4D5D2` Mist Silver secondary text, `#FBFBFB` Pure Snow White primary ink).
   - `lib/features/shell/app_shell.dart` & `lib/features/settings/settings_screen.dart` — Removed the Light/Dark theme toggle button from the AppBar and the Appearance selector card from Settings.
   - `lib/shared/widgets/stockflow_loading_skeleton.dart` — Updated dark shimmer tones to `#272422` → `#36302B`.
   - `COLOR_PALETTES.md` — Documented **Palette 02 — Obsidian, Glacier Steel & Warm Umber** as the active Dark-First Main Theme.
   - `WorkflowTracker` and `LoginScreen` were kept intact as requested.


2. **Verification:**
   - `flutter analyze`: `No issues found!`
