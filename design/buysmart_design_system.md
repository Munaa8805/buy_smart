---
name: "BuySmart"
description: "Dark-mode mobile shopping design system pairing warm obsidian surfaces with energetic orange and crisp white accents."
---

## Overview

BuySmart is a modern mobile e-commerce experience built around clarity, speed, and tactile warmth. Its dark-first palette keeps product photography and pricing front and center while reducing visual fatigue during extended browsing. Warm orange (`#FF6B2B`) drives primary actions—adding to cart, filtering active categories, and confirming checkout—while crisp white surfaces and typography anchor hierarchy and scannability.

The visual style is **Corporate / Modern** minimalism: generous spacing on a strict 4px/8px grid, tonal surface layering without heavy drop shadows, and clean geometric typography.

## Colors

BuySmart uses a dark-mode-first palette seeded from vibrant warm orange (`#FF6B2B`) with deep charcoal-espresso surfaces, warm off-white text, and crisp white high-contrast accents. Semantic status colors (`success`, `warning`, `error`) are reserved strictly for stock availability, ratings, and form feedback.

- **Primary & Accent Orange:** Warm orange (`#FF6B2B`) highlights primary CTAs, active navigation states, and featured deal badges.
- **White Accent:** Pure white (`#FFFFFF`) provides high-contrast emphasis for key headings, active category pills, and primary card highlights.
- **Surface Hierarchy:** Deep neutral layers step outward from `surface-container-lowest` (`#170B07`) to `surface` (`#1D100C`), `surface-container` (`#2A1C17`), and `surface-container-high` (`#352721`) without pure `#000000` halation.

```yaml
colors:
  brand-orange: "#FF6B2B"
  on-brand-orange: "#261813"
  brand-white: "#FFFFFF"
  on-brand-white: "#1D100C"
  success: "#4ADE80"
  on-success: "#052E16"
  warning: "#FBBF24"
  on-warning: "#261813"
  light:
    primary: "#A83900"
    on-primary: "#FFFFFF"
    primary-container: "#FF6B2B"
    on-primary-container: "#5C1C00"
    secondary: "#94492B"
    on-secondary: "#FFFFFF"
    secondary-container: "#FE9E79"
    on-secondary-container: "#773317"
    tertiary: "#006686"
    on-tertiary: "#FFFFFF"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FFF8F6"
    on-background: "#261813"
    surface: "#FFF8F6"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#FFF1EC"
    surface-container: "#FFE9E2"
    surface-container-high: "#FDE3DA"
    surface-container-highest: "#F7DDD4"
    on-surface: "#261813"
    on-surface-variant: "#594138"
    outline: "#8D7167"
    outline-variant: "#E2BFB3"
  dark:
    primary: "#FFB59A"
    on-primary: "#5B1B00"
    primary-container: "#FF6B2B"
    on-primary-container: "#5C1C00"
    secondary: "#FFB59A"
    on-secondary: "#591D03"
    secondary-container: "#763216"
    on-secondary-container: "#FD9D78"
    tertiary: "#71D2FF"
    on-tertiary: "#003547"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#1D100C"
    on-background: "#F7DDD4"
    surface: "#1D100C"
    surface-container-lowest: "#170B07"
    surface-container-low: "#261813"
    surface-container: "#2A1C17"
    surface-container-high: "#352721"
    surface-container-highest: "#41312C"
    on-surface: "#F7DDD4"
    on-surface-variant: "#E2BFB3"
    outline: "#A98A7F"
    outline-variant: "#594138"
```

## Typography

BuySmart pairs **Alatsi** for geometric, confident display and section headings with **Instrument Sans** for crisp, legible product titles, descriptions, and form controls, plus **Spline Sans Mono** for SKUs, stock counts, and tabular pricing metadata.

```yaml
typography:
  display-lg:
    fontFamily: "Alatsi"
    fontSize: 40px
    fontWeight: 400
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Alatsi"
    fontSize: 28px
    fontWeight: 400
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Alatsi"
    fontSize: 34px
    fontWeight: 400
    lineHeight: 40px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Alatsi"
    fontSize: 24px
    fontWeight: 400
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Alatsi"
    fontSize: 20px
    fontWeight: 400
    lineHeight: 26px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Instrument Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-sm:
    fontFamily: "Spline Sans Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

BuySmart is designed mobile-first (`390px` viewport) with a fluid single-column or 2-column product grid inside `16px` horizontal page margins and `12px`–`16px` grid gutters. Persistent bottom navigation (`72px` height) anchors destination screens with matching bottom clearance on scrollable main content.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy is communicated through **tonal surface steps** and subtle `1px` `outline-variant` borders rather than heavy shadows. Cards sit on `surface-container` (`#2A1C17`) over `surface` (`#1D100C`), while interactive inputs and elevated sheets step up to `surface-container-high` (`#352721`).

## Shapes

Friendly, modern pill and rounded-rectangle geometry unifies the interface: full pills (`9999px`) for category chips and primary CTAs, `16px` (`lg`) for product cards, and `12px` (`md`) for form inputs and thumbnails.

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are crisp and responsive: button presses and chip selections settle in `120ms`, while product detail transitions and drawer reveals ease out over `220ms`. Respect `prefers-reduced-motion` and animate only `transform`, `opacity`, and `color`.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Direct, helpful, and transparent—focused on clear product specs, honest stock counts, and verified ratings without marketing fluff.
- **Capitalisation:** Sentence case for headings, labels, and buttons; Title Case for brand and product names.
- **Button and action labels:** Action-oriented verb phrases (`Add to Cart`, `Sign In`, `Create Account`, `Browse Products`).
- **Numbers, dates, and units:** Tabular numerals for prices (`$129.00`), stock counts (`14 in stock`), and star ratings (`4.8`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
