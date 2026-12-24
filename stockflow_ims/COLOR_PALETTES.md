# StockFlow IMS — Color Palette Trials & Design Tokens

> **Purpose:** Tracks each color palette group tested across `stockflow_ims` (excluding the Login screen) so we can compare visual harmony, contrast, and industrial usability side by side before choosing the final production palette.

---

## Unified Claymorphism — Soft Matte Pastel & Indigo *(Active)*
**Design System:** App-wide Claymorphism (excluding `LoginScreen`) with inflated pastel surfaces, dual shadows, and soft indigo/emerald/amber/coral accents.

| Token / Role | Hex | Name | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- |
| `ClayPalette.canvasTop/Mid/Bottom` | `#E7EDF6` → `#EDF1F8` → `#F3F0F7` | Cool Mist → Soft Lavender | Global matte clay background (`ClayBackground`) |
| `ClayPalette.surface` | `#F2F5FB` | Soft Clay | Inflated `ClayCard`, `AppBar`, `Drawer`, floating bottom dock & inputs |
| `ClayPalette.shadowDark` / `shadowLight` | `#BCC8DC` / `#FFFFFF` | Cool Slate / Pure White | Dual outer shadows (bottom-right drop + top-left highlight) |
| `brandPrimary` / `ClayPalette.indigo` | `#5B6CF9` | Soft Indigo | Primary CTAs, hero banners, active tabs/nav orb |
| `brandAccent` / `ClayPalette.sky` | `#0EA5E9` | Sky Blue | Secondary accents & radial aura |
| `ClayPalette.inkPrimary` / `inkSecondary` | `#1E293B` / `#64748B` | Deep Slate / Slate | High-contrast readable text across all clay surfaces |

---

## High-Contrast Pure Black & Crisp White Cards *(Archived Trial)*
**Design System:** Pure `#000000` Normal Black Background + Crisp `#FFFFFF` White Cards with Saturated Module Accents

| Token / Role | Hex | Name | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- |
| `canvasLight` / `canvasDark` | `#091417` → `#302722` | Midnight Edition → Warm Espresso | Two-tone vertical gradient background behind `#FFFFFF` cards |
| `spotlightBg` | `#0A0A0C` | Near-Black | Top AppBar & Navigation Drawer |
| `spotlightBgDeep` | `#141418` | Dark Charcoal | Floating bottom navigation dock |
| `paperLight` | `#FFFFFF` | Pure White | Crisp white cards, inputs, dropdowns & sheets |
| `brandPrimary` / `brandAccent` | `#2563EB` / `#0284C7` | Royal / Ocean Blue | Primary CTAs, FAB & active highlights |
| `onSurface` / `onSurfaceVariant` | `#0F172A` / `#475569` | Deep Slate / Slate | High-contrast dark ink inside white cards |

---

## Premium Midnight Velvet & Champagne Gold *(Archived Trial)*
**Design System:** Executive Glassmorphic UI (Midnight Velvet + Sapphire & Champagne Gold Aura + Frosted Slate-Indigo)

| Token / Role | Hex | Name | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- |
| `canvasDark` | `#0A0D14` | Midnight Velvet | Deep atmospheric background behind frosted glass |
| `spotlightBg` | `#111827` | Deep Slate-Indigo | Distinct Header & Navigation Drawer |
| `paperDark` | `#151D2C` | Frosted Slate-Glass | Elevated translucent card & dock base |
| `brandPrimary` / `spotlightPill` | `#E5B869` | Champagne Gold | Primary CTAs, FAB, active pills & warm aura |
| `brandAccent` | `#60A5FA` | Sapphire Blue | Secondary accents & cool ambient aura |
| `paperLight` / `pewterBorder` | `#F8FAFC` / `#CBD5E1` | Ice White / Cool Silver | High-contrast readable text (30–40+ friendly) |

---

## Curated Signature — Calm Midnight Mint & Glacier *(Archived Trial)*
**Curated From:** Palettes 02, 03, 05, 07 & Option A (`COLOR_PALETTES.md` synthesis for maximum calm & contrast)

| Token / Role | Hex | Name | Source | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- | :--- |
| `canvasDark` / `onBrandPrimary` | `#091417` | Midnight Edition | Palette 07 | Deep, calm dark teal-obsidian canvas & CTA ink |
| `spotlightBg` | `#0E131D` | Deep Obsidian | Option A | AppBar & Drawer frame |
| `paperDark` | `#1B2426` (`#2D2E2B`) | Pine Charcoal / Olive | Palette 03 | Calm frosted glass card surfaces |
| `brandPrimary` / `spotlightPill` | `#B9CABE` | Mint Mist | Palette 03 | Calm sage-mint primary CTAs, FAB & active pills |
| `brandAccent` | `#9BB3BE` | Glacier Steel Blue | Palette 02 | Cool steel-blue secondary highlights & data |
| `warningAmber` / `industrialAmber` | `#D5BE99` | Champagne Sand | Palette 05 | Soft, muted warm sand highlights |
| `pewterBorder` / `umberAccent` | `#A7B1B3` / `#50605A` | Mirror Mirror / Deep Pine | Palettes 07 & 03 | Crisp subtitles & subtle structural borders |
| `paperLight` | `#EBF1ED` | Frosted Ice White | Palette 03 | Soft, eye-friendly primary dark-mode ink |

---

## Palette 07 — Professional Analyzing Financial Data *(Archived Trial)*
**Source:** Octet Design — *Serious / Professional* (`https://octet.design/colors/mood-based/serious-professional/`)

| Token / Role | Hex | Name | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- |
| `brandPrimary` / `spotlightPill` | `#B8C7D2` | Winter Blizzard | Primary CTAs, FAB, active Spotlight pills, spline curve |
| `pewterBorder` / `slateText` | `#A7B1B3` | Mirror Mirror | Subtitles, metadata, secondary borders |
| `brandAccent` | `#8F8578` | Schooner | Warm metallic secondary accent & ambient aura |
| `umberAccent` | `#565A5A` | Carbon Dating | Deep borders & structural accents |
| `paperDark` | `#353434` (`#22292B`) | Jet | Frosted glass card surfaces & shimmer highlights |
| `canvasDark` / `onBrandPrimary` | `#091417` | Midnight Edition | Primary Midnight Teal-Obsidian canvas & CTA ink |

---

## Option A — Midnight Obsidian Glass *(Archived Trial)*
**Design System:** Mobile-First Frosted Glassmorphic UI (Deep Obsidian + Ambient Aura + Warm Gold & Sky Accents)

| Token / Role | Hex | Name | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- |
| `canvasDark` | `#0B0F17` | Midnight Obsidian | Primary app background with ambient Gold/Sky/Emerald light pools |
| `paperDark` | `#131A24` | Frosted Obsidian | Translucent glass cards (`rgba(255,255,255,0.09)` → `0.035` + `1px` specular rim) |
| `spotlightBg` | `#0E131D` | Deep Obsidian | AppBar, Drawer, Hero surface |
| `brandPrimary` | `#E5B869` | Warm Gold | Primary CTAs, FAB, active Spotlight pills, spline chart |
| `brandAccent` | `#38BDF8` | Frosted Sky | Secondary accents, module highlights |
| `paperLight` / `pewterBorder` | `#F4F5F7` / `#94A3B8` | Warm Ivory / Muted Slate | High-contrast dark-mode primary text & subtitles |

---

## Palette 06 — Financial Analysis Team Meeting (Balanced Authority & Warmth) *(Archived Trial)*
**Source:** Octet Design — *Serious / Professional* (`https://octet.design/colors/mood-based/serious-professional/`)

| Token / Role | Hex | Name | Usage in StockFlow IMS |
| :--- | :--- | :--- | :--- |
| `paperLight` | `#EBECE8` | Dashing | Soft off-white cards & `onBrandPrimary` ink (zero white glare) |
| `canvasLight` | `#BEB8B0` | Silver Cloud | Eye-friendly, low-glare main scaffold background |
| `brandAccent` / `pewterBorder` | `#978978` | Curio Brown | Secondary accents, borders, warning amber, chart highlights |
| `brandPrimary` / `spotlightPill` | `#6D5D46` | Mexican Chocolate | Primary CTAs, FAB, active spotlight pill, spline chart line |
| `spotlightBgDeep` / `umberAccent` | `#2D2A2A` | Shoe Wax | Hero gradient end, secondary text (`onSurfaceVariant`) |
| `spotlightBg` / `onSurface` | `#07090F` | Narwhal Grey | AppBar, Drawer, Hero gradient start, primary text ink |

---

## Palette 05 — Espresso, Champagne Sand & Alabaster *(Archived Trial)*
- **Source:** [Octet Design — Social Media Color Palette](https://octet.design/colors/palette/social-media-color-palette-1731926905/)
- **Mood:** Eye-friendly warm industrial — soft **Champagne Sand (`#D5BE99`)** background and **Soft Warm Oat (`#EFE9DE`)** cards (eliminating harsh white glare), paired with deep espresso headers (`#1E1814` → `#5A463A`) and burnished gold (`#BB8D55`) controls.

### Raw Swatches
| Hex | Name | Role |
| :--- | :--- | :--- |
| `#D5BE99` | Champagne Sand | Eye-friendly scaffold background (`canvasLight`) |
| `#EFE9DE` | Soft Warm Oat | Low-glare card, sheet, and dock surfaces (`paperLight`) |
| `#BB8D55` | Burnished Gold | Primary CTA buttons, FAB, active nav/filter pills, spline curve (`brandPrimary`) |
| `#7F776F` | Warm Stone | Secondary metadata and muted labels (`slateText`, `onSurfaceVariant`) |
| `#5A463A` | Roasted Umber | Hero gradient end, structural accents (`umberAccent`, `spotlightBgDeep`) |
| `#1E1814` | Deep Espresso | AppBar, Drawer, Hero start, primary text & ink on Gold (`spotlightBg`, `onBrandPrimary`) |

---

## Palette 04 — Smoked Mauve & Slate Noir *(Archived Trial)*
- **Source:** [Octet Design — Personalized App Color Palette](https://octet.design/colors/palette/personalized-app-color-palette-1731928050/)
- **Mood:** Refined editorial dark UI — noir charcoal canvas, smoked slate cards, espresso taupe depth, and dusty smoked-mauve primary accents with porcelain-white typography.

### Raw Swatches
| Hex | Name | Role |
| :--- | :--- | :--- |
| `#1D1C1D` | Noir Charcoal | Primary scaffold canvas (`canvasDark`, `spotlightBgDeep`) |
| `#4D4847` | Espresso Taupe | Hero gradient start, structural card borders, elevated surfaces (`umberAccent`, `surfaceContainerHigh`) |
| `#5C5A59` | Warm Graphite | Highest container tier (`surfaceContainerHighest`) |
| `#6D6A6B` | Ash Pewter | Outlines and muted accents (`slateText`, `outline`) |
| `#907783` | Smoked Mauve | Primary CTA buttons, FAB, active nav/filter pills, spline chart (`brandPrimary`, `spotlightPill`) |
| `#F6F6F6` | Porcelain White | Primary text, headings, icons, and crisp ink on Smoked Mauve (`paperLight`, `onBrandPrimary`) |

---

## Palette 03 — Sage Graphite & Mint Mist *(Archived Trial)*
- **Source:** [Octet Design — Mobile Wallet Color Palette](https://octet.design/colors/palette/mobile-wallet-color-palette-1731928114/)
- **Mood:** Calm fintech/warehouse precision — deep carbon black canvas, olive charcoal elevated cards, pine-slate structural borders, and crisp mint-mist interactive controls.

### Raw Swatches
| Hex | Name | Role |
| :--- | :--- | :--- |
| `#121212` | Carbon Black | Primary scaffold canvas (`canvasDark`, `spotlightBgDeep`) and dark ink on Mint Mist (`onBrandPrimary`) |
| `#2D2E2B` | Olive Charcoal | Elevated cards, AppBar, Drawer, bottom dock, and unselected filter chips (`paperDark`, `spotlightBg`) |
| `#50605A` | Deep Pine Slate | Structural outlines and elevated container accents (`umberAccent`, `surfaceContainerHighest`) |
| `#81938A` | Muted Sage | Secondary highlights and metadata accents (`brandAccent`, `slateText`) |
| `#B9CABE` | Mint Mist | Primary CTA buttons, FAB, active nav/filter pills, spline chart (`brandPrimary`, `spotlightPill`) |
| `#EBF1ED` | Frosted Ice White | Primary text, headings, and icons (`paperLight`, `onSurface`) |

---

## Palette 02 — Obsidian, Glacier Steel & Warm Umber *(Archived Trial)*
- **Source:** [Octet Design — Mobile Shopping Color Palette](https://octet.design/colors/palette/mobile-shopping-color-palette-1731927500/)
- **Mood:** Sleek dark-first precision — deep obsidian canvas paired with warm umber depth, cool glacier-steel primary controls, and crisp snow-white typography.

### Raw Swatches
| Hex | Name | Role |
| :--- | :--- | :--- |
| `#131212` | Obsidian Black | Primary scaffold canvas (`canvasDark`, `spotlightBgDeep`) and dark ink on primary buttons (`onBrandPrimary`) |
| `#68513F` | Deep Umber | Warm bronze structural outline & subtle card warmth (`umberAccent`) |
| `#A5967C` | Warm Sand | Secondary accents, radial highlights, chart/icon accents (`brandAccent`) |
| `#9BB3BE` | Glacier Steel Blue | Primary CTA buttons, FAB, active nav/filter pills (`brandPrimary`, `spotlightPill`) |
| `#D4D5D2` | Mist Silver | Secondary metadata, borders, inactive nav/tab labels (`pewterBorder`, `onSurfaceVariant`) |
| `#FBFBFB` | Pure Snow White | Primary text, headings, icons (`paperLight`, `onSurface`) |

### Notes
- Light/Dark mode switching was removed from the AppBar and Settings; **Dark Mode (`ThemeMode.dark`)** is now the single main theme.
- `WorkflowTracker` retains its Web semantic stage/icon colors (`#1D4ED8`, `#4338CA`, `#15803D`, `#10B981`, `#EF4444`) as requested.
- `LoginScreen` remains untouched.

---

## Palette 01 — Warm Charcoal & Marigold *(Archived Trial)*
- **Source:** [Octet Design — App Subscription Color Palette](https://octet.design/colors/palette/app-subscription-color-palette-1731927314/)
- **Mood:** Warm industrial precision — grounded charcoal-graphite headers paired with crisp alabaster cards, warm stone canvas, and energetic marigold accents.

### Raw Swatches
| Hex | Name | Role |
| :--- | :--- | :--- |
| `#FDFDFD` | Crisp Alabaster | Light-mode card, dialog, and bottom-sheet surfaces (`paperLight`) |
| `#E8E8E7` | Warm Stone | Light-mode page scaffold canvas (`canvasLight`) |
| `#BAC0BE` | Cool Pewter | Subtle card borders, dividers, and dark-mode muted labels (`pewterBorder`) |
| `#F1C183` | Soft Apricot | Secondary highlights, radial accents, chart secondary series (`brandAccent`) |
| `#F6A242` | Vibrant Marigold | Primary CTA buttons, FAB, active nav/tab highlights (`brandPrimary`) |
| `#3C3D48` | Charcoal Graphite | AppBar, Drawer, SpotlightTabs, dark hero headers (`spotlightBg`) |

### Designer Contrast & Accessibility Notes
- **60% Neutral Canvas:** `#E8E8E7` canvas + `#FDFDFD` cards create a clean, low-glare separation without harsh pure-white-on-white flattening.
- **30% Structural Anchor:** `#3C3D48` (and `#282932` deep stop) anchors the AppBar, Navigation Drawer, `SpotlightTabs`, and Dashboard welcome hero.
- **10% Accent & Ink:** Primary buttons, FAB, and the center Quick Action button use `#F6A242` with **`#1E1F26` Charcoal Ink** (`onBrandPrimary`) instead of white text, guaranteeing strong WCAG contrast on warm orange-gold.
- **Dark Mode Adaptation:** Uses `#22232A` canvas and `#32333D` elevated charcoal cards with `#BAC0BE` (`16%`) borders and `#F1C183` / `#F6A242` highlights.
- **Login Screen:** Intentionally untouched (`login_screen.dart` retains its 9:16 HEG facility backdrop and black-tinted liquid glass card).

---

*(Add Palette 02, Palette 03, etc. below as new palette groups are tested.)*
