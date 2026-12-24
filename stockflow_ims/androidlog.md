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




### 2026-12-23 — Session 55: Fix Android Back Button Exiting App From Home Tabs (`AppShell`)
1. **Root Cause:**
   - `AppShell` switches between modules (`dashboard`, `requests`, `inventory`, `returns`, `stock-in`, `stock-out`, `audit-logs`, `reports`, `profile`, `settings`) via `setState(() => _activeKey = key)` rather than pushing `Navigator` routes. Pressing the Android system back button/gesture on any module tab popped the root `AppShell` route and exited the app immediately.
2. **Fix (`lib/features/shell/app_shell.dart`):**
   - Wrapped `AppShell`'s `Scaffold` in `PopScope(canPop: currentDest.key == 'home', onPopInvokedWithResult: ...)` so Android Back closes the Drawer if open, or calls `_selectModule('home')` to return to the Home Hub on every module tab. On `home`, `canPop` stays `true` for normal exit.
3. **Verification:**
   - `flutter analyze lib/features/shell/app_shell.dart`: `No issues found!`

### 2026-12-23 — Session 54: Fix Missing `PARTIAL` Requests in Dispatch (`StockOutFormScreen`)
1. **Root Cause (Compared Against Web `src/app/stock-out/stock-out.ts`):**
   - Flutter only called `GET /material-requests?status=PARTIALLY_ISSUED` and placed `status=PARTIAL` inside `.catchError(...)`. When the API returned HTTP `200` with an empty list for `PARTIALLY_ISSUED`, the fallback never ran, so `PARTIAL` requests were hidden.
2. **Fix (`lib/features/inventory_ops/stock_out_form_screen.dart`):**
   - Updated `_loadApprovedRequests()` to fetch `APPROVED`, `PARTIAL`, and `PARTIALLY_ISSUED` **in parallel** via `Future.wait` (with each partial call falling back to an empty `PageResult` on error), matching the web app.
   - Deduplicated merged requests by `requestId` (`Set<int>`), excluded `ISSUED` / `CANCELLED` / `REJECTED`, and added `_isPartialStatus()` with uppercase normalization for `_filteredRequests` and `partialCount`.
3. **Verification:**
   - `flutter analyze lib/features/inventory_ops/stock_out_form_screen.dart`: `No issues found!`

### 2026-12-22 — Session 53: Fix `GridView.count` Safe-Area Gap & Bottom Dock Label Clearance
- Added `padding: EdgeInsets.zero` to all 4 nested `GridView.count` widgets (`dashboard_screen.dart`, `home_hub_screen.dart`, `stock_out_screen.dart`, `reports_screen.dart`) to eliminate the unintended `MediaQuery.padding.bottom` blank gap injected below `shrinkWrap: true` grids inside `Scaffold(extendBody: true)`.
- Slightly tightened `_NavSlot` padding and increased floating clay dock height from `68` to `72` in `app_shell.dart` so labels never clip.

### 2026-12-22 — Session 52: Full-App Claymorphism Redesign (Login Untouched)
1. **Global Theme & Shared Primitives:**
   - Promoted `lib/shared/widgets/clay_card.dart` (`ClayPalette`, `ClayBackground`, `ClayCard`, `ClayIconBubble`, `ClayRowTile`, `ClayPill`, `ClayIconButton`); kept `lib/features/dashboard/widgets/clay_card.dart` as a re-export.
   - Updated `lib/core/theme/app_theme.dart` (`AppTheme.light()`) to the unified Claymorphism palette (`#E7EDF6 → #EDF1F8 → #F3F0F7` canvas, `#F2F5FB` cards, `#5B6CF9` indigo primary, `#1E293B` / `#64748B` slate ink, rounded `26px` cards, `18px` inputs/buttons, `32px` sheets).
   - Swapped `AmbientGlassBackground` → `ClayBackground` in `lib/main.dart` and restyled `_SplashScreen` in Claymorphism.
   - Delegated `GlassCard` / `AmbientGlassBackground` in `lib/shared/widgets/glass_card.dart` to `ClayCard` / `ClayBackground`.
2. **Shared Widgets & Shell:**
   - Restyled `kpi_card.dart`, `status_filter_dropdown.dart`, `count_badge.dart`, `status_badge.dart`, `confirm_action_sheet.dart`, `stockflow_loading_skeleton.dart`, `empty_state_view.dart`, `stockflow_section_header.dart`, and `stockflow_spline_chart.dart`.
   - Redesigned `app_shell.dart` (light matte clay `AppBar` with `ClayIconButton`s, light clay `Drawer` with `ClayCard` identity header & indigo active pill, puffy floating clay bottom dock with glowing center Quick Action orb) and `home_hub_screen.dart` (indigo clay identity hero + 2-column `ClayCard` / `ClayIconBubble` module grid).
   - Swept and fixed dark-background white/light text in `audit_logs_screen.dart`, `stock_in_screen.dart`, `stock_out_screen.dart`, `requests_screen.dart`, `request_form_screen.dart`, and `returns_screen.dart`.
   - Removed redundant inner `ClayBackground` & `Theme` wrapper from `dashboard_screen.dart`.
   - `lib/features/login/login_screen.dart` intentionally left untouched as requested.

### 2026-12-22 — Session 51: Claymorphism Dashboard Redesign
1. **Files Created / Updated:**
   - `lib/features/dashboard/widgets/clay_card.dart` — Created reusable Claymorphism primitives (`ClayPalette`, `ClayCard`, `ClayIconBubble`, `ClayRowTile`, `ClayPill`) featuring dual outer shadows (soft bottom-right slate-blue + top-left white highlight), inflated gradient faces, crisp white specular rim borders, and `AnimatedScale` press feedback.
   - `lib/features/dashboard/widgets/category_donut_chart.dart` — Added optional `clayStyle` mode with rounded-cap arcs, soft pastel palette, inflated 3D center disc, and puffy legend rows.
   - `lib/features/dashboard/dashboard_screen.dart` — Applied Claymorphism exclusively to the Dashboard: soft matte pastel canvas (`#E7EDF6` → `#EDF1F8` → `#F3F0F7` with subtle radial pools), inflated indigo hero banner, `_ClayKpiCard` 2×2 grid, puffy Quick Actions tiles, clay-styled Donut & Monthly Consumption Trend cards, and `ClayRowTile` / `ClayPill` panels (`Low Stock`, `Top Used`, `Current Stock Ledger`, `Expiry Tracking`, `Recent Activity`). Other screens retain their existing theme.

### 2026-12-19 — Session 50: Tighten `LiquidGlassBar` Outer Transparent Layer
1. **Files Updated:**
   - `shaders/liquid_glass.frag` — Replaced the wide `outerGlow` / `outerAlpha` halo outside the liquid glass shape (`inM <= 0.001`) with a tight `6px` bottom-edge shadow so there is no dark/transparent slab above the bar.
   - `lib/shared/widgets/liquid_glass_bar.dart` — Removed the outer rectangular `BackdropFilter` wrapper around the shader and reduced `LiquidGlassBar` height from `92` to `78` (`60px` icon row, `8px` bottom margin).
   - `lib/features/shell/app_shell.dart` — Adjusted `LiquidGlassBarInset(bottomInset: 72, ...)` to match the tighter dock height.
2. **Verification:**
   - `flutter analyze`: `No issues found!`

### 2026-12-19 — Session 49: Lift Nested `FloatingActionButton`s Above `LiquidGlassBar`
1. **Root Cause:**
   - `AppShell` uses `extendBody: true` with `LiquidGlassBar(height: 92)` in `bottomNavigationBar`, so nested `Scaffold`s inside `_buildBody` placed their `FloatingActionButton.extended` (`New Request`, `New Return`, `Add Item`, `Receive Stock`, `Issue Stock`) behind the translucent bottom dock.
2. **Files Updated:**
   - `lib/shared/widgets/liquid_glass_bar.dart` — Added `LiquidGlassBarInset` (`InheritedWidget`) exposing `LiquidGlassBarInset.of(context)` (returns `0.0` when pushed standalone outside `AppShell`).
   - `lib/features/shell/app_shell.dart` — Wrapped `_buildBody(currentDest.key)` in `LiquidGlassBarInset(bottomInset: 86, ...)`.
   - `lib/features/requests/requests_screen.dart`, `lib/features/returns/returns_screen.dart`, `lib/features/catalog/catalog_screen.dart`, `lib/features/inventory_ops/stock_in_screen.dart`, `lib/features/inventory_ops/stock_out_screen.dart` — Wrapped `FloatingActionButton.extended` in `Padding(padding: EdgeInsets.only(bottom: LiquidGlassBarInset.of(context)), ...)`.
3. **Verification:**
   - `flutter analyze`: `No issues found!`

### 2026-12-19 — Session 48: Allow Uncertified / Expired HTTPS Certificates for Company Gateways (`main.dart`)
1. **Reference `HEG` App Match (`D:\coding\Company-Fullstack new\HEG\lib\main.dart` & `AndroidManifest.xml`):**
   - Verified `AndroidManifest.xml` in `stockflow_ims` already matches `HEG` (`INTERNET` permission + `android:usesCleartextTraffic="true"`).
   - Found that `HEG` handles expired/self-signed HTTPS certificates in `lib/main.dart` via `HttpOverrides.global` + `badCertificateCallback`.
2. **HTTPS Certificate Override (`lib/main.dart`):**
   - Added `_HegHttpOverrides extends HttpOverrides` and set `HttpOverrides.global = _HegHttpOverrides()` in `main()`, permitting `badCertificateCallback` for `103.85.92.70` and `192.168.9.228`.

### 2026-12-18 — Session 47: Unique `applicationId` (`com.heg.ims.stockflow_ims`) for Separate App Install
1. **Android Package / Application ID (`android/app/build.gradle.kts`, `AndroidManifest.xml`):**
   - Changed `namespace` and `applicationId` from `com.example.flutter_demo_app` to `com.heg.ims.stockflow_ims` (matching `com/heg/ims/stockflow_ims/MainActivity.kt`) so Android installs this APK as a separate app instead of prompting to update the existing app.
   - Updated `android:label` to `"HEG IMS"` in `AndroidManifest.xml` so it is clearly distinguishable on the device launcher.

### 2026-12-18 — Session 46: Switch `ApiConfig` to HTTP Port 80 (`http://103.85.92.70`)
1. **API Configuration (`lib/core/config/api_config.dart`):**
   - Added `externalHost = 'http://103.85.92.70'` and pointed `gatewayBaseUrl` to `externalHost` for HTTP port 80 testing.
   - Verified `android:usesCleartextTraffic="true"` is enabled in `android/app/src/main/AndroidManifest.xml`.

### 2026-12-17 — Session 45: GLSL Fragment Shader Liquid Glass Bottom Bar (`liquid_glass.frag`)
1. **Custom GLSL Fragment Shader (`shaders/liquid_glass.frag`, `pubspec.yaml`):**
   - Wrote a Flutter `runtime_effect.glsl` shader computing a rounded-pill SDF Fresnel rim, subtle prismatic edge dispersion, top-arc liquid specular highlight, and gentle caustic sheen (`uSize`, `uTime`), registered under `flutter.shaders` in `pubspec.yaml`.
2. **`LiquidGlassBar` & `AppShell` (`lib/shared/widgets/liquid_glass_bar.dart`, `app_shell.dart`):**
   - Created `LiquidGlassBar` layering `FragmentProgram` (`CustomPaint`) over `BackdropFilter(sigmaX: 24, sigmaY: 24)` with reduced-motion awareness and a graceful gradient fallback.
   - Enabled `extendBody: true` on `AppShell` and wrapped the bottom navigation dock in `LiquidGlassBar`.

### 2026-12-17 — Session 44: Filter Dropdown Label Spacing & Dark-Background Text Visibility
1. **Shared `StatusFilterDropdown` (`status_filter_dropdown.dart`, `catalog_screen.dart`):**
   - Moved the filter label above the white `DropdownButtonFormField` with `4px` top spacing and `6px` bottom spacing in crisp `#E2E8F0` light text so it never overlaps the border or disappears against the dark background.
   - Switched `CatalogScreen` to use `StatusFilterDropdown` for consistency across **Inventory**, **Requests**, **Returns**, **Issue Stock (Dispatch)**, and **Reports**.
2. **Dark-Background Count Labels (`requests_screen.dart`, `returns_screen.dart`):**
   - Updated `N request(s) loaded` and `N return(s) loaded` to `#E2E8F0` for clear visibility on the dark gradient background.

### 2026-12-17 — Session 43: `ERP Item Code` & `Store (Baan PO)` Stock IN Mode
1. **Item Master `ERP Item Code` (`catalog_models.dart`, `catalog_item_form_screen.dart`, `catalog_screen.dart`):**
   - Added optional `erpItemCode` field to `CatalogItem`, `CatalogItem.fromJson`, and create/update payloads.
   - Added `ERP Item Code (Optional)` input (`e.g., ERP-1001`) to `CatalogItemFormScreen` and displayed `ERP: <code>` badge & detail row in `CatalogScreen`.
2. **Stock IN `Store (Baan PO)` Mode (`inventory_models.dart`, `inventory_service.dart`, `stock_in_form_screen.dart`, `stock_in_screen.dart`):**
   - Added `StorePoLookup` model and `lookupStorePo(poNo, lineNo)` calling `GET /stock-in/store-po/lookup`, plus `transactionType`, `poNumber`, `poLineNumber`, `storeVendor` on `StockInRecord` (with nullable `vendorId`).
   - Added initial unselected **Transaction Type** toggle (`Purchase (Vendor)` vs `Store (Baan PO)`) in `StockInFormScreen` with prompt until selected, PO Number + PO Line Number lookup, Baan PO details card, `!mapped` / `remainingPoQty <= 0` guard, auto-filled `Receive Qty *` & `Rate (₹) *`, and `STORE` submission.
   - Updated `StockInScreen` cards and `Copy CSV` to include `Transaction Type`, `PO Number`, `PO Line`, and `Store Vendor`.

### 2026-12-16 — Session 42: Global Background Controller (`MaterialApp.builder`) & Text Visibility Fix
1. **Unified Global Background Everywhere (`main.dart`, `app_theme.dart`):**
   - Set `scaffoldBackgroundColor: Colors.transparent` in `AppTheme.light()` so child `Scaffold`s (`StockInScreen`, `StockOutScreen`, `CatalogScreen`, `RequestsScreen`, `ReturnsScreen`, and pushed forms/details) never paint over the global background.
   - Wrapped `MaterialApp.builder` in `main.dart` with `AmbientGlassBackground`, making `lib/shared/widgets/glass_card.dart` the **single global controller** for every screen's background across the entire app (except `LoginScreen`, which keeps its 9:16 `heg.png` backdrop).
2. **Dark-Background Text & Button Visibility (`stock_out_screen.dart`, `stock_in_screen.dart`, `audit_logs_screen.dart`, `dashboard_screen.dart`, `request_form_screen.dart`):**
   - Styled all headers, counters, and buttons sitting directly on the dark gradient background in crisp white (`Colors.white` / `#CBD5E1`) while keeping text inside white `Card`s dark (`#0F172A` / `#475569`).

### 2026-12-16 — Session 41: Two-Tone Gradient Background (`#091417` → `#302722`)
1. **Two-Color Combo Background (`glass_card.dart`, `COLOR_PALETTES.md`):**
   - Updated `AmbientGlassBackground` to a smooth top-to-bottom vertical gradient from `#091417` (*Midnight Edition*) through `#1C2326` to `#302722` (*Warm Espresso*) behind crisp `#FFFFFF` cards.

### 2026-12-16 — Session 40: Octet Serious/Professional Background (`#25232A`) + White Cards
1. **Background Update (`app_theme.dart`, `COLOR_PALETTES.md`):**
   - Updated `canvasLight` / `canvasDark` from `#000000` to `#25232A` (*Professional Women* from Octet Design's *Serious / Professional* collection) for a softer, low-glare slate-charcoal background behind crisp `#FFFFFF` cards and `#0A0A0C` / `#141418` header/footer.

### 2026-12-16 — Session 39: Pure Black Background (`#000000`) & Crisp White Cards (`#FFFFFF`)
1. **High-Contrast Black & White System (`app_theme.dart`, `main.dart`, `glass_card.dart`):**
   - Set `scaffoldBackgroundColor` and `AmbientGlassBackground` to normal pure black (`#000000`), `spotlightBg` (AppBar/Drawer) to `#0A0A0C`, and `spotlightBgDeep` (Bottom Dock) to `#141418`.
   - Set all `Card`, `GlassCard`, `InputDecoration`, `Dialog`, `BottomSheet`, and `EmptyStateView` surfaces to crisp white (`#FFFFFF`) with `#0F172A` primary ink and `#475569` secondary ink for maximum readability.
   - Updated Home module icon badges (`home_hub_screen.dart`) to saturated colors (`#2563EB`, `#EA580C`, `#059669`, `#DB2777`, `#D97706`, `#0284C7`, `#7C3AED`, `#E11D48`, `#0D9488`, `#475569`) and styled section headers on the black background in crisp white.
   - Marked **High-Contrast Pure Black & Crisp White Cards** as Active in `COLOR_PALETTES.md`.

### 2026-12-16 — Session 38: Premium Midnight Velvet & Champagne Gold Polish
1. **Executive Glass Palette (`app_theme.dart`, `glass_card.dart`):**
   - Upgraded to **Premium Midnight Velvet & Champagne Gold**: `#0A0D14` (*Midnight Velvet*) canvas, `#111827` (*Deep Slate-Indigo*) header/drawer, `#151D2C` (*Frosted Slate-Glass*) card surfaces, `#E5B869` (*Champagne Gold*) primary CTAs, and `#60A5FA` (*Sapphire Blue*) secondary accents & ambient aura.
   - Enhanced `GlassCard` specular sheen (`0.11` → `0.035` white frost) and deeper drop shadows (`0.42` alpha).
2. **Home Module Icon Glows (`home_hub_screen.dart`):**
   - Enlarged module icon containers to `42×42` with `0.22` alpha colored outer glow so every section tile feels tactile and premium.
   - Marked **Premium Midnight Velvet & Champagne Gold** as Active in `COLOR_PALETTES.md`.

### 2026-12-16 — Session 37: Unified `StatusFilterDropdown` Across All Filtered Screens
1. **Created Shared `StatusFilterDropdown<T>` (`lib/shared/widgets/status_filter_dropdown.dart`):**
   - Reusable full-width dropdown filter displaying all status/section options with live count badges in a single vertical menu without horizontal scrolling or clipped labels.
2. **Replaced All Remaining `SpotlightTabs`:**
   - `requests_screen.dart`: `Request Status Filter`
   - `returns_screen.dart`: `Return Status Filter`
   - `stock_out_form_screen.dart`: `Request Queue Filter`
   - `reports_screen.dart`: `Report Section`

### 2026-12-16 — Session 36: Distinct Header/Body Separation & Multi-Color Home Module Combo
1. **Header vs Background Separation (`app_theme.dart`):**
   - Updated `spotlightBg` (AppBar/Drawer) to `#162032` (*Deep Navy-Slate*) vs `#091417` (*Midnight Edition*) canvas, and `brandPrimary` to `#E5B869` (*Warm Gold*) with `#9EB9E1` (*Steel Blue*) secondary accent so the top header, bottom dock, and body separate cleanly.
2. **Multi-Color Glass Module Combo (`home_hub_screen.dart`, `glass_card.dart`):**
   - Increased `GlassCard` accent radial glow (`0.22` alpha) and colored border (`0.42` alpha).
   - Assigned distinct, calm combo colors to each module on `HomeHubScreen`: `Dashboard` (`#9EB9E1` Steel Blue), `Requests` (`#F6A242` Warm Marigold), `Inventory` (`#10B981` Emerald), `Returns` (`#C08497` Smoked Mauve), `Stock IN` (`#E5B869` Champagne Gold), `Dispatch` (`#38BDF8` Sky Blue), `Audit Logs` (`#A78BFA` Soft Violet), `Reports` (`#FB923C` Warm Amber-Coral), `Profile` (`#6EE7B7` Mint), `Settings` (`#CBD5E1` Silver).

### 2026-12-16 — Session 35: Inventory Status Filter Dropdown (`catalog_screen.dart`)
1. **Replaced Horizontal Filter Tabs with Dropdown (`lib/features/catalog/catalog_screen.dart`):**
   - Replaced the horizontal scrolling `SpotlightTabs` strip with a full-width `DropdownButtonFormField<String>` (**Stock Status Filter**) showing all 6 statuses (`ALL`, `ACTIVE`, `INACTIVE`, `BLOCKED`, `LOW STOCK`, `OUT OF STOCK`) with live count badges in a single vertical menu without horizontal scrolling or clipping.

### 2026-12-16 — Session 34: High-Contrast Typography Boost & Inventory Card Redesign
1. **Global Font Size & Contrast Upgrade (`app_theme.dart`):**
   - Brightened `paperLight` (`onSurface`) to `#F8FAFC` and `pewterBorder` / `slateText` (`onSurfaceVariant`) to `#CBD5E1` for effortless readability across all pages (targeting users aged 30–40+).
   - Added an explicit, larger `TextTheme` to `AppTheme.dark()` (`titleLarge` 22px, `titleMedium` 18px, `titleSmall` 16px, `bodyLarge` 16.5px, `bodyMedium` 15px, `bodySmall` 13.5px, `labelSmall` 12.5px) and brighter card borders (`0.16` alpha).
2. **Inventory Card Redesign (`catalog_screen.dart`):**
   - Upgraded `_ItemCard` to `GlassCard` with `18px` bold item names, `ITM-XXXX` code pill, a **3-column high-contrast stat strip** (`Available`, `Min Level`, `Cost Price`), `7px` stock health bar, and clear `Block`/`Edit` actions.

### 2026-12-16 — Session 33: Curated Signature Palette — Calm Midnight Mint & Glacier
1. **Synthesized Curated Palette (`app_theme.dart`, `category_donut_chart.dart`):**
   - Cherry-picked the calmest, highest-harmony swatches from `COLOR_PALETTES.md` into one unified palette:
     - `#091417` (*Midnight Edition*) canvas + `#0E131D` (*Deep Obsidian*) AppBar/Drawer + `#1B2426` (*Pine Charcoal*) glass cards.
     - `#B9CABE` (*Mint Mist*) primary CTAs/pills, `#9BB3BE` (*Glacier Steel Blue*) secondary accents, `#D5BE99` (*Champagne Sand*) soft warm highlights, `#A7B1B3` (*Mirror Mirror*) / `#50605A` (*Deep Pine Slate*) borders & subtitles, and `#EBF1ED` (*Frosted Ice White*) eye-friendly text.
   - Harmonized `category_donut_chart.dart` slices and all `HomeHubScreen` & `Dispatch Records` domain accents to use this unified calm system.
   - Logged **Curated Signature — Calm Midnight Mint & Glacier** as Active in `COLOR_PALETTES.md`.

### 2026-12-16 — Session 32: Domain-Mapped Palettes (`Construction Site` & `Professional Workplace`)
1. **Palette Tokens (`app_theme.dart`):**
   - Added named constants for **Construction Site** (`steelBlue #9EB9E1`, `steelSlate #92ACCB`, `industrialStone #99918E`, `industrialAmber #B78747`, `industrialBronze #70594B`, `industrialEspresso #302722`) and **Professional Workplace** (`workplacePlatinum #DBDFE1`, `workplaceSilver #B5BCC1`, `workplacePewter #8D8E8F`, `workplaceTaupe #68625E`, `workplaceUmber #4C3F35`, `workplaceCharcoal #161513`).
2. **Domain Mapping (`home_hub_screen.dart`, `stock_out_screen.dart`, `audit_logs_screen.dart`):**
   - **Warehouse & Operations:** `Inventory` (`steelBlue`), `Stock IN` (`industrialAmber`), `Dispatch` (`steelSlate`), `Returns` (`industrialBronze`), and `Dispatch Records` KPI cards use **Construction Site** accents.
   - **Executive & Governance:** `Audit Logs` (`workplaceSilver`), `Reports` (`workplacePlatinum`), and `Settings` (`workplacePewter`) use **Professional Workplace** monochrome accents.

### 2026-12-16 — Session 31: New Material Request Form Glass Redesign (`request_form_screen.dart`)
1. **Redesigned `RequestFormScreen` (`lib/features/requests/request_form_screen.dart`):**
   - Wrapped form in `AmbientGlassBackground` and replaced boxy nested outlined containers with `GlassCard`s.
   - Replaced truncated `Department` / `Requested By` / `Request Date` boxes with a clean `Request Details` glass header (date pill + full-width metadata lines, zero truncation).
   - Redesigned each line item into a compact `GlassCard` with an `ITEM #N` badge, full-width `Select Item *` dropdown, and a 2-column `Qty *` + `Remarks (optional)` row.

### 2026-12-16 — Session 30: Palette 07 — Professional Analyzing Financial Data
1. **Color Palette Update (`app_theme.dart`):**
   - Applied Octet Design's *Serious / Professional — Professional Analyzing Financial Data* palette (`#B8C7D2` Winter Blizzard, `#A7B1B3` Mirror Mirror, `#8F8578` Schooner, `#565A5A` Carbon Dating, `#353434` Jet, `#091417` Midnight Edition) across the Midnight Glass UI:
     - `#091417` Midnight Edition canvas + `#0D1B1F` AppBar/Drawer + `#22292B`/`#353434` frosted glass surfaces.
     - `#B8C7D2` Winter Blizzard primary CTAs, active pills, and spline curve with `#091417` ink, paired with `#8F8578` Schooner warm accents and `#A7B1B3` Mirror Mirror subtitles.
   - Harmonized `category_donut_chart.dart` and `stockflow_loading_skeleton.dart` (`#22292B` → `#353434`).
   - Logged Palette 07 as Active in `COLOR_PALETTES.md`.

### 2026-12-16 — Session 29: Dedicated Home Page First (`HomeHubScreen`)
1. **Home Page First (`lib/features/home/home_hub_screen.dart`):**
   - Created `HomeHubScreen` as the landing screen after login, featuring the Identity Glass Card (tap → Profile) and **All Menus** (`Dashboard`, `Requests`, `Inventory`, `Returns`, `Stock IN`, `Dispatch`, `Audit Logs`, `Reports`, `Profile`, `Settings`) as interactive `GlassCard` widgets.
2. **Shell & Navigation (`app_shell.dart`, `dashboard_screen.dart`):**
   - Set `_activeKey = 'home'` as the default initial route in `AppShell`, added a 1-tap `Back to Home` arrow in the AppBar when inside any module, and updated the bottom frosted glass dock (`Home`, `Dashboard`, Center QR Orb, `Inventory`/`Requests`, `More`).
   - Removed the duplicate module grid from `DashboardScreen` so `Dashboard` stays focused on KPIs, charts, and alerts.

### 2026-12-16 — Session 28: Option A — Midnight Obsidian Glass Redesign & Home Module Hub
1. **Midnight Obsidian Glass Theme (`app_theme.dart`, `main.dart`):**
   - Switched primary app theme to `ThemeMode.dark` (`AppTheme.dark()`) using **Midnight Obsidian Glass**: `#0B0F17` canvas, `#131A24` frosted card surfaces, `#E5B869` Warm Gold primary CTAs, `#38BDF8` Frosted Sky secondary accents, `#10B981` Emerald, `#F59E0B` Amber, `#F43F5E` Coral, `#F4F5F7` Warm Ivory text, and `#94A3B8` Muted Slate subtitles.
   - Login screen (`lib/features/login/login_screen.dart`) remains untouched.
2. **Reusable Glass System (`lib/shared/widgets/glass_card.dart`, `app_shell.dart`, `kpi_card.dart`, `spotlight_tabs.dart`):**
   - Created `AmbientGlassBackground` (subtle Gold/Sky/Emerald radial aura pools) and `GlassCard` (translucent frost gradient, `1px` specular rim, optional `BackdropFilter`, accent glow, tactile press scale).
   - Wrapped `AppShell` body in `AmbientGlassBackground` and upgraded `KpiCard` and `SpotlightTabs` to native glass widgets.
3. **Home Page = All Sections Glass Widget Hub (`dashboard_screen.dart`):**
   - Added `_buildWorkspaceGlassGrid` (`All Modules`) displaying every role-accessible section (`Inventory`, `Requests`, `Returns`, `Stock IN`, `Dispatch`, `Reports`, `Audit Logs`, `Profile`) as interactive `GlassCard` widgets with live counts/subtitles and 1-tap navigation.
   - Updated `COLOR_PALETTES.md` (marked Option A as Active).

### 2026-12-16 — Session 27: Executive Glass & Stone UI Polish
1. **Crisp Low-Glare Surface Hierarchy (`app_theme.dart`):**
   - Refined `canvasLight` to `#E4E2DD` (Soft Warm Stone) and `paperLight` to `#F6F5F1` (Crisp Warm Ivory) with `#ECEAE5` input fills and `#D3CFC7` subtle borders so cards, buttons, and typography separate cleanly with zero white glare.
2. **True Frosted Glass Bottom Navigation (`app_shell.dart`):**
   - Added `ClipRRect` + `BackdropFilter(sigmaX: 18, sigmaY: 18)` frosted glass blur (`0.86` alpha) and specular `1.1px` highlight border on the floating bottom navigation pill.
   - Replaced legacy blue drawer icon border with `AppTheme.brandAccent`.
3. **Scannable Components (`status_badge.dart`, `kpi_card.dart`):**
   - Added `6px` status indicator dots and subtle `1px` borders to `StatusBadge` pills for instant readability.
   - Increased `KpiCard` padding and icon badge sizing (`34x34`) for cleaner mobile hierarchy.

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
