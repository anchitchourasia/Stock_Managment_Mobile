# StockFlow IMS — Color Palette Trials & Design Tokens

> **Purpose:** Tracks each color palette group tested across `stockflow_ims` (excluding the Login screen) so we can compare visual harmony, contrast, and industrial usability side by side before choosing the final production palette.

---

## Palette 06 — Financial Analysis Team Meeting (Balanced Authority & Warmth) *(Active)*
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
