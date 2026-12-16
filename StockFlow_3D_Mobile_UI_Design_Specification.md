# StockFlow Mobile App --- 3D UI/UX Design Specification

**Product:** HEG StockFlow --- Inventory & Asset Management System\
**Platform:** Android-first mobile application\
**Design direction:** Premium enterprise UI with selective 3D, neo-glass
surfaces and subtle motion\
**Reference web application:** `anchitchourasia/Stock_Managment-UI`,
branch `v1`\
**Document purpose:** A practical visual and implementation brief for
designing the mobile application while preserving the existing StockFlow
workflows.

------------------------------------------------------------------------

## 1. Product vision

Create a polished mobile companion to the existing StockFlow web
application. The mobile experience should feel modern, dimensional and
premium, but remain practical for warehouse staff, approvers,
storekeepers and auditors working in real operational environments.

The guiding principle is:

> **Enterprise clarity first. 3D depth second.**

Use 3D to create hierarchy, identity and delight---not to obscure data,
slow down common tasks or make forms difficult to operate.

### Design balance

-   **70% functional enterprise UI:** readable typography, clear forms,
    predictable navigation, strong contrast and accessible controls.
-   **30% immersive 3D treatment:** dimensional brand mark,
    product/warehouse illustrations, layered cards, subtle lighting,
    depth and purposeful transitions.

The result should not look like a game interface or a decorative
concept-only dashboard. It must look and behave like a real
inventory-management product.

------------------------------------------------------------------------

## 2. Existing product scope to preserve

The mobile app is a replication and mobile adaptation of the existing
StockFlow web application. Do not replace its business workflows with
generic e-commerce or sales features.

Preserve the modules and concepts already present in the web UI:

1.  Employee-code login and session handling.
2.  Warehouse dashboard.
3.  Department dashboard.
4.  Navigation drawer and notifications.
5.  Inventory list and item details.
6.  Item QR/identification view.
7.  Stock IN receipt.
8.  Stock OUT issue.
9.  New material request.
10. Approval inbox and request tracking.
11. Material return.
12. Return inspection and approval.
13. Audit logs.
14. Reports and analytics.
15. Settings, appearance and dark mode.

Preserve the existing role-based access model. The UI should show
actions only when the signed-in user's role and permissions allow them.
Existing roles include ADMIN, APPROVER, ITEMISSUER, ITEMRECEIVER,
STOREKEEPER, AUDITOR and REQUESTER. Confirm exact permissions against
the backend/API before implementation; do not infer permissions from
role names.

### Important workflow rules

-   Keep the existing Employee Code sign-in flow unless the backend
    explicitly supports a different method.
-   Preserve request states and approval stages from the current
    application.
-   Preserve stock receipt and issue information, including vendor,
    invoice, material request and FIFO batch selection where applicable.
-   Preserve return inspection and approval steps.
-   Preserve audit history and reporting filters.
-   Do not invent new business rules, status values, calculations or API
    fields during visual redesign.

------------------------------------------------------------------------

## 3. Visual identity

### 3.1 Brand direction

Use the existing HEG and StockFlow identity. Keep the brand recognizable
while giving the mobile UI a more refined visual system.

**Brand mood:** trustworthy, precise, industrial, modern, efficient and
technology-forward.

### 3.2 Core palette

  ------------------------------------------------------------------------
  Token                              Suggested color Usage
  --------------------- ---------------------------- ---------------------
  Deep Navy                                `#102B55` App bars, navigation,
                                                     dark surfaces

  Midnight                                 `#071A36` Dark-mode background
                                                     and hero surfaces

  Royal Blue                               `#155EEF` Primary actions,
                                                     selected states,
                                                     links

  Electric Blue                            `#2F80FF` Focus glow and
                                                     restrained highlights

  Teal                                     `#14B8A6` Success, completed
                                                     steps, positive
                                                     indicators

  Amber                                    `#F59E0B` Low-stock and pending
                                                     attention

  Alert Red                                `#F43F5E` Critical stock alerts
                                                     and destructive
                                                     actions

  Mist                                     `#F3F6FC` Light-mode page
                                                     background

  White                                    `#FFFFFF` Cards and form
                                                     surfaces

  Slate                                    `#64748B` Secondary text and
                                                     metadata
  ------------------------------------------------------------------------

Use semantic colors consistently. Never communicate status through color
alone; include text and/or an icon.

### 3.3 Typography

Use a clean, highly legible sans-serif family such as **Inter**,
**Roboto** or the platform's native system font.

Suggested hierarchy: - Screen title: 22--26 sp, semibold. - Section
heading: 16--18 sp, semibold. - Card title: 14--16 sp, semibold. - Body
and form labels: 13--15 sp. - Metadata: 11--12 sp, with adequate
contrast. - KPI value: 24--30 sp, bold.

Avoid overly thin fonts, tiny labels and excessive all-caps text.

------------------------------------------------------------------------

## 4. 3D visual language

### 4.1 3D elements to use

1.  **3D StockFlow cube:** dimensional app mark for splash, login and
    empty states.
2.  **Warehouse illustration:** subtle isometric warehouse or industrial
    facility illustration for onboarding or dashboard header.
3.  **Product imagery:** realistic but lightweight product thumbnails in
    inventory and item details.
4.  **Layered KPI cards:** slight elevation and soft shadows; use
    restrained highlights to distinguish key values.
5.  **Dimensional chart accents:** subtle depth on chart markers or
    summary cards, not heavy 3D chart walls.
6.  **Floating action button:** a clearly elevated primary scan/action
    control where appropriate.
7.  **Depth-aware transitions:** short scale, fade and slide transitions
    when moving between related surfaces.

### 4.2 Glassmorphism rules

Glass effects should be used selectively: - Use translucent surfaces for
overlays, drawer layers, notification panels or a dashboard hero
accent. - Keep text on glass surfaces high contrast. - Use blur
sparingly and provide a solid fallback surface. - Do not put long forms,
dense tables or critical audit data on highly transparent backgrounds. -
Avoid excessive glow, reflections, gradients and nested glass cards.

### 4.3 Elevation and depth

Create a consistent elevation system: - Level 0: page background. -
Level 1: standard cards. - Level 2: selected/interactive cards. - Level
3: floating action button, bottom sheet and modal. - Level 4: drawer or
full-screen overlay.

Shadows should be soft and realistic. Keep surfaces aligned to a
consistent grid; do not tilt operational screens or controls.

### 4.4 Motion

Motion must be purposeful and short: - Tap feedback: subtle scale or
elevation change. - Screen transition: approximately 180--260 ms. -
Bottom sheet: smooth slide-up. - Drawer: slide-in with a dimmed scrim. -
KPI/chart entrance: one-time gentle reveal; do not replay on every minor
refresh. - Loading: use skeletons or compact progress indicators rather
than large decorative animations.

Respect Android reduced-motion/accessibility preferences. Never make
animation necessary to understand status or complete a task.

------------------------------------------------------------------------

## 5. Navigation and app structure

### Recommended primary navigation

Use a five-destination bottom navigation for frequent mobile tasks:

1.  **Home**
2.  **Inventory**
3.  **Scan** --- prominent central action, if scanning is supported by
    the implementation.
4.  **Activity** --- requests, approvals and operational activity,
    filtered by permissions.
5.  **More** --- secondary modules and settings.

The More area or navigation drawer should expose: - Dashboard -
Inventory - Stock IN - Stock OUT - Material Requests - Material
Returns - Audit Logs - Reports - Settings - Logout

Do not expose inaccessible modules to a role that cannot use them. If
the current web app uses a different role-specific menu, reproduce the
actual permission-based menu.

### Navigation behavior

-   Keep the current location visually clear.
-   Use both icon and text labels for primary navigation.
-   Preserve back navigation and unsaved-form warnings.
-   Avoid placing critical actions behind multiple menu levels.
-   Use a consistent app bar with back button, screen title and relevant
    contextual action.

------------------------------------------------------------------------

## 6. Screen-by-screen design specification

## Screen 1 --- Splash

**Purpose:** Establish product identity while the app initializes.

**Layout:** - Deep navy background with a subtle blue gradient. - Large
dimensional StockFlow cube in the center. - StockFlow name and
"Inventory & Asset Management System". - Small HEG identity near the
lower area. - Compact progress indicator at the bottom.

**3D treatment:** The cube may have a soft rim light and gentle idle
rotation. Keep the animation short and low-power.

**States:** loading, initialization failure and update-required (only if
supported).

## Screen 2 --- Login

**Purpose:** Authenticate the employee.

**Layout:** - Light surface with a restrained blue hero shape or
warehouse illustration. - StockFlow logo and welcome heading. - Employee
Code field. - Keep-me-signed-in option only if supported by the current
authentication behavior. - Primary Sign In button. - Clear validation
and server-error messages. - HEG footer branding.

**3D treatment:** Small 3D cube illustration in the header; do not let
it push the login form below the fold.

**Usability:** Large touch targets, visible field labels, keyboard-safe
layout and clear focus/error states. Do not add password or SSO fields
unless the existing backend supports them.

## Screen 3 --- Warehouse Dashboard

**Purpose:** Give warehouse users a fast operational overview.

**Top area:** - Greeting and employee/warehouse context. - Notification
button with unread indicator. - Profile or account shortcut.

**KPI cards:** Use the existing available dashboard metrics, such as
inventory value, stock items, low-stock alerts and pending approvals.
Bind values to actual API data; do not hardcode sample figures in
production.

**Supporting sections:** - Inventory by category. - Recent activity. -
Quick actions permitted for the signed-in role.

**3D treatment:** A compact 3D warehouse/cube accent in the hero area
and gently elevated KPI cards. Keep charts flat or lightly dimensional
for readability.

## Screen 4 --- Department Dashboard

**Purpose:** Show department-specific consumption and activity.

**Content:** - Department name and context. - Consumption value and
units issued. - Categories used. - Pending approvals where relevant. -
Department consumption trend. - Recent activity.

**3D treatment:** A small dimensional department/warehouse illustration
or highlighted metric card. Do not use a large 3D object that competes
with the chart.

**Access:** Show this screen only where the current application grants
department-dashboard access.

## Screen 5 --- Navigation Drawer

**Purpose:** Provide access to secondary modules.

**Layout:** - Employee avatar/initials, employee code and department. -
Clearly separated navigation items. - Active item highlight. - Settings
and Logout anchored near the bottom.

**3D treatment:** Use a layered navy panel with a subtle translucent
scrim behind it. Keep menu rows flat and easy to tap.

## Screen 6 --- Notifications

**Purpose:** Surface actionable system updates.

**Content examples:** pending approval, successful stock-in, approved
return and low-stock alert---only when these events are produced by the
application.

**Layout:** - Group notifications by date. - Show event icon, concise
title, related reference and time. - Unread indicator. - Mark as read
and View All actions if supported.

**3D treatment:** Slightly elevated notification sheet over the current
screen. Avoid glass blur behind small text.

## Screen 7 --- Inventory List

**Purpose:** Find and inspect stock items quickly.

**Layout:** - Search field. - Scan/QR shortcut where supported. - Filter
button. - Category chips. - In-stock filter. - Product rows/cards
showing image, item code, name, unit, quantity and stock status. -
Empty, loading and error states.

**3D treatment:** Product thumbnails can use realistic isolated imagery
with subtle shadows. Keep the list container itself mostly flat to
support fast scanning.

**Interaction:** Search and filters should be responsive, retain filter
state appropriately and support pagination if the API does.

## Screen 8 --- Item Details & QR

**Purpose:** Display a complete item record.

**Layout:** - Product image and item name. - Item code/SKU and status. -
QR code or identifier, if provided by the system. - Key fields such as
quantity, minimum stock, standard cost and last purchase. -
Overview/history tabs if the web product supports the same data. -
Edit/block actions only when permitted.

**3D treatment:** Product image may sit on a soft elevated stage. QR
code must remain high contrast, square, undistorted and scannable.

## Screen 9 --- Stock IN Receipt

**Purpose:** Record received stock.

**Suggested mobile flow:** 1. Receipt details. 2. Vendor and invoice
information. 3. Add/select item rows. 4. Review quantities, rates,
expiry/batch details where applicable. 5. Review total and submit.

**UI elements:** date, vendor, invoice number, item list, add item,
quantity, rate, expiry/batch fields where supported, total and submit
action.

**3D treatment:** Use a restrained stepper and elevated review summary.
Keep all form fields on solid surfaces.

**Validation:** Preserve backend validation and required fields. Show
errors next to the relevant field.

## Screen 10 --- Stock OUT Issue

**Purpose:** Issue stock against the applicable material
request/workflow.

**Layout:** - Issue date and issued-by context. - Material request
selection. - FIFO batch selection where required. - Available quantity
and expiry details. - Quantity-out and rate. - Total value. - Issue
Stock action.

**3D treatment:** Selected batch may use a highlighted elevated card.
Use clear selection indicators; do not make the batch carousel or
animation ambiguous.

**Safety:** Clearly show available quantity and prevent or explain
invalid quantities according to actual backend rules.

## Screen 11 --- New Material Request

**Purpose:** Allow a requester to submit a material requirement.

**Layout:** - Department. - Requester identity. - Purpose. - Requested
item rows with quantity and remarks. - Low-stock/context alert only if
supported by actual data. - Workflow progress preview. - Submit Request.

**3D treatment:** A clean multi-step form with a subtle progress line.
Avoid decorative 3D backgrounds behind fields.

## Screen 12 --- Approval Inbox

**Purpose:** Let authorized approvers review pending requests.

**Layout:** - HOD/Admin inbox tabs only if those inboxes exist for the
signed-in role. - Request reference and item summary. - Requester and
department. - Current status and date. - Approve, Modify and Reject
actions according to permission and workflow.

**3D treatment:** Elevated request cards with a strong status label. Use
confirmation bottom sheets for consequential actions.

**Interaction:** Require confirmation and optional reason where the
backend workflow requires it. Prevent double submission while an action
is processing.

## Screen 13 --- All Material Requests

**Purpose:** Track request lifecycle.

**Layout:** - Status filters such as All, Pending, Modify, Approved and
Issued, matching actual supported states. - Request cards with
reference, items, requester, department, date and status. - Detail
navigation and workflow timeline.

**3D treatment:** Keep the timeline lightly dimensional with clear stage
markers. Status labels must remain text-readable.

## Screen 14 --- Material Return

**Purpose:** Create a return record.

**Layout:** - Return date. - Return type. - Department. - Reason. -
Item/batch selection and quantity. - Submit Return.

**3D treatment:** Use a simple item-selection card and an elevated
bottom action area. Keep the form compact and predictable.

## Screen 15 --- Inspect & Approve Returns

**Purpose:** Let authorized users inspect and process returned material.

**Layout:** - Return search/list. - Return reference and item summary. -
Submitted/received/approval workflow state. - Inspection details and
actions such as Mark Received or Approve Return, where permitted.

**3D treatment:** A vertical progress timeline with subtle depth. Use
explicit labels for every stage.

## Screen 16 --- Audit Logs

**Purpose:** Provide a traceable record of system activity.

**Layout:** - Date range filter. - Action filter. - Table/entity
filter. - Audit event cards with action, time, user, table/entity and
record reference. - Detail view for additional change information if
available.

**3D treatment:** Minimal. Audit records are information-dense and
should prioritize legibility over visual effects.

## Screen 17 --- Reports & Analytics

**Purpose:** Present stock and consumption insights.

**Layout:** - Report tabs/categories that exist in the current
application. - Date range controls. - Consumption chart. - Stock
summary/ledger. - In quantity, out quantity and closing stock where
available. - Category breakdown. - Export action if supported.

**3D treatment:** Lightly elevated metric cards and dimensional chart
markers. Avoid perspective charts that distort values.

**Data integrity:** Charts must reflect API data and clearly show units,
time range and empty/error states.

## Screen 18 --- Settings & Appearance

**Purpose:** Manage account and app preferences.

**Layout:** - Employee identity and department. - Theme selection:
Light, Dark or System if supported. - Session timeout. - Notifications
preferences if supported. - About StockFlow. - Logout.

**3D treatment:** Subtle layered settings cards. Keep toggles and rows
conventional and accessible.

## Screen 19 --- Dark Mode

Dark mode is a theme variant of all applicable screens, not a separate
workflow.

**Guidelines:** - Use midnight/navy backgrounds rather than pure black
everywhere. - Use elevated blue-gray surfaces. - Keep text contrast
high. - Reduce glow and saturated gradients. - Preserve semantic status
colors. - Ensure charts, QR codes and product images remain clear.

------------------------------------------------------------------------

## 7. Reusable component system

Build a consistent component library before implementing every screen.

### Core components

-   `StockFlowAppBar`
-   `StockFlowBottomNavigation`
-   `StockFlowNavigationDrawer`
-   `StockFlowKpiCard`
-   `StockFlowSectionHeader`
-   `StockFlowSearchField`
-   `StockFlowFilterChips`
-   `StockFlowItemCard`
-   `StockFlowStatusBadge`
-   `StockFlowFormField`
-   `StockFlowPrimaryButton`
-   `StockFlowSecondaryButton`
-   `StockFlowConfirmationSheet`
-   `StockFlowWorkflowTimeline`
-   `StockFlowNotificationCard`
-   `StockFlowEmptyState`
-   `StockFlowLoadingSkeleton`
-   `StockFlowErrorState`
-   `StockFlowChartCard`

### Component behavior

Every reusable component should define: - Default state. -
Pressed/focused state. - Disabled state. - Loading state where
applicable. - Error state where applicable. - Light and dark theme. -
Accessibility label and semantics.

------------------------------------------------------------------------

## 8. Responsive layout and interaction rules

Design for common Android phone sizes, including compact devices and
larger phones.

-   Use safe areas for status bar, camera cutout and gesture navigation.
-   Use scrollable content rather than fixed-height forms.
-   Keep primary actions reachable near the bottom.
-   Use a sticky bottom action area for long forms where appropriate.
-   Use bottom sheets for contextual selection and confirmation.
-   Use full-screen flows for camera/QR scanning.
-   Support keyboard insets and automatic scroll-to-focused-field.
-   Use touch targets of approximately 48 dp or larger.
-   Avoid horizontal scrolling for critical form content.
-   Do not rely on hover interactions.
-   Ensure long names, references and quantities wrap or truncate safely
    without hiding essential information.

------------------------------------------------------------------------

## 9. Accessibility and operational usability

Warehouse users may work in bright, noisy or time-constrained
environments.

-   Maintain strong text/background contrast.
-   Do not use color as the only status indicator.
-   Provide readable labels and units.
-   Make error messages actionable.
-   Support larger system font sizes.
-   Provide accessible names for icons and controls.
-   Ensure QR/barcode scanning has a manual fallback where the workflow
    allows it.
-   Keep frequently used actions easy to reach.
-   Avoid excessive animation and unnecessary network-heavy assets.
-   Provide clear offline/network failure feedback; do not imply a
    transaction succeeded until the server confirms it.

------------------------------------------------------------------------

## 10. Technical implementation direction

The existing web application is Angular. The mobile replication guide in
the repository specifies Flutter for the mobile app.

**Recommended separation:** - Existing web application: Angular. -
Mobile application: Flutter. - Backend: existing StockFlow services/API
gateway. - Authentication: existing Employee Code/session contract. -
Data: existing API models and workflow states.

### Flutter UI implementation

Use: - Flutter Material 3 as the accessible interaction foundation. -
Theme extensions/design tokens for colors, spacing, radii and
elevation. - Reusable widgets for all common UI patterns. -
`AnimationController`/implicit animations for lightweight motion. - Rive
or Lottie only for selected branded/illustrative animations. - GLB/3D
rendering only where the device performance and product value justify
it. - Cached and optimized product images. - A chart library for
responsive 2D charts.

Do not make the entire app a 3D scene. Use native Flutter widgets for
forms, lists, navigation and operational controls. 3D assets should be
decorative or supportive, not the primary interaction layer.

### API and data rules

-   Reuse existing endpoints and response contracts.
-   Do not invent API paths, fields or status enums.
-   Keep API base URLs in environment configuration, not hardcoded in
    widgets.
-   Use secure HTTPS endpoints for deployed environments.
-   Respect existing role permissions on both client and server.
-   Treat server responses as authoritative for stock balances and
    workflow transitions.
-   Handle loading, empty, error, timeout and retry states.
-   Avoid displaying sample/demo values as real inventory data.

------------------------------------------------------------------------

## 11. Performance requirements

3D effects must not compromise day-to-day usability.

-   Prefer pre-rendered optimized 3D illustrations for non-interactive
    objects.
-   Avoid multiple continuously animated 3D models on one screen.
-   Lazy-load large imagery and charts.
-   Cache product thumbnails appropriately.
-   Use lightweight shadows and blur.
-   Pause decorative animations when screens are not visible.
-   Test on mid-range Android devices, not only flagship phones.
-   Provide a reduced-effects mode or honor system accessibility
    preferences.

------------------------------------------------------------------------

## 12. Design and development sequence

### Phase 1 --- Foundations

1.  Confirm existing web screens, routes, roles and API contracts.
2.  Establish design tokens and light/dark themes.
3.  Create typography, spacing, icon and elevation rules.
4.  Build app shell, app bar, drawer and bottom navigation.

### Phase 2 --- Core read experiences

5.  Splash and login.
6.  Warehouse and department dashboards.
7.  Inventory list and item details.
8.  Notifications and stock alerts.

### Phase 3 --- Core transactions

9.  Stock IN.
10. Stock OUT and FIFO batch selection.
11. New material request.
12. Approval inbox and request tracking.
13. Material return and inspection.

### Phase 4 --- Governance and insights

14. Audit logs.
15. Reports and analytics.
16. Settings and dark mode.

### Phase 5 --- Quality

17. Validate each role and permission.
18. Test real API data and failure cases.
19. Check accessibility and performance.
20. Compare every mobile workflow with the existing web application.

------------------------------------------------------------------------

## 13. Acceptance checklist

A screen is ready only when:

-   [ ] It follows the StockFlow design system.
-   [ ] It preserves the corresponding web workflow.
-   [ ] It respects role-based access.
-   [ ] It uses real API data rather than hardcoded production values.
-   [ ] Loading, empty, error and success states are designed.
-   [ ] Forms support validation and keyboard-safe scrolling.
-   [ ] Buttons show processing state and prevent accidental duplicate
    submissions.
-   [ ] Light and dark themes are readable.
-   [ ] 3D decoration does not reduce readability or task speed.
-   [ ] The screen works on compact and large Android devices.
-   [ ] Accessibility labels and touch targets are adequate.
-   [ ] The screen has been tested on a mid-range Android device.

------------------------------------------------------------------------

## 14. Final design principle

StockFlow should feel like a premium industrial operations product:
confident navy surfaces, precise blue accents, clear information
hierarchy, realistic product visuals, a recognizable dimensional cube
identity and subtle motion.

**Do not sacrifice usability for visual effects.** A warehouse employee
should be able to find an item, receive stock, issue a material or
submit a request quickly and confidently---even with one hand and under
time pressure.

**Target outcome:** A visually distinctive 3D-inspired mobile
application that faithfully carries the existing HEG StockFlow workflows
into a practical, responsive Android experience.
