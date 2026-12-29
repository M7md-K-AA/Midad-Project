---
name: "Midad Library — Material 3 Design System"
description: "Modern-heritage Material Design 3 system for Midad Library (مِدَادْ), pairing warm parchment light mode and tonal charcoal dark mode with literary terracotta and antique brass accents."
---

## Overview

**Midad Library (مِدَادْ)** is a modern Arabic and English university & public library book-borrowing application. Its visual identity translates the warm, scholarly calm of classic ink, parchment, calligraphy, and antique brass into a crisp, contemporary **Material Design 3 (M3)** mobile interface.

- **Brand Personality:** Refined, scholarly, calm, and tactile without heavy skeuomorphism or visual clutter.
- **Target Audience:** University students, researchers, and public library patrons browsing, reserving, and managing physical and academic book loans in both Arabic (RTL) and English (LTR).
- **Architecture:** Modular, Flutter BLoC-ready component hierarchy with clear loading, loaded, empty, and error feedback states.

## Colors

The color system is built on two deliberate, non-inverted literary palettes:

- **Dark Mode (Warm Espresso Charcoal):** Uses a deep espresso-ink base (`#151311`) with zero cold or bluish grays, conveying depth strictly through **tonal surface stepping** (`#151311` → `#1F1C18` → `#2A2520`) paired with subtle 1px warm bronze hairline borders (`#38312A`). Primary text uses warm off-white (`#EAE4DC`) and secondary text uses muted taupe-gray (`#9E9589`). Primary actions use Warm Antique Brass (`#C5A059`) and secondary accents use Warm Terracotta (`#CC745F`)—never pink or salmon tones.
- **Light Mode (Manuscript & Parchment):** Uses an antique parchment canvas (`#F8EFE2`) with subtle organic paper grain, aged paper cards (`#EADFCE`), and delicate antique brass hairline borders (`#A47F40` at 35–45% opacity), paired with ink charcoal (`#221E1A`), muted sepia (`#6B5E52`), muted crimson (`#8E281F`), and antique brass (`#A47F40`).

```yaml
colors:
  light:
    primary: "#8E281F"
    on-primary: "#F8EFE2"
    primary-container: "#F2D9D5"
    on-primary-container: "#4A120D"
    secondary: "#A47F40"
    on-secondary: "#151311"
    secondary-container: "#EFE3CD"
    on-secondary-container: "#423115"
    background: "#F8EFE2"
    on-background: "#221E1A"
    surface: "#F8EFE2"
    on-surface: "#221E1A"
    surface-container-low: "#EADFCE"
    surface-container: "#EADFCE"
    surface-container-high: "#E2D4C0"
    surface-container-highest: "#D9C9B2"
    on-surface-variant: "#6B5E52"
    outline: "#6B5E52"
    outline-variant: "#D4C3A8"
    success: "#2E6F4E"
    on-success: "#F8EFE2"
    warning: "#8C5E14"
    on-warning: "#F8EFE2"
    error: "#A83228"
    on-error: "#F8EFE2"
    error-container: "#F7D9D6"
    on-error-container: "#4A120D"
  dark:
    primary: "#C5A059"
    on-primary: "#151311"
    primary-container: "#3B2F1B"
    on-primary-container: "#F0DEC0"
    secondary: "#CC745F"
    on-secondary: "#151311"
    secondary-container: "#38211D"
    on-secondary-container: "#EED2CD"
    background: "#151311"
    on-background: "#EAE4DC"
    surface: "#151311"
    on-surface: "#EAE4DC"
    surface-container-low: "#1F1C18"
    surface-container: "#1F1C18"
    surface-container-high: "#2A2520"
    surface-container-highest: "#2A2520"
    on-surface-variant: "#9E9589"
    outline: "#857C71"
    outline-variant: "#38312A"
    success: "#72B08E"
    on-success: "#151311"
    warning: "#D4A857"
    on-warning: "#151311"
    error: "#D46A5E"
    on-error: "#151311"
    error-container: "#421F1B"
    on-error-container: "#F2CFCB"
```

## Typography

Editorial literary typography pairs **Playfair Display** for English headings with **Plus Jakarta Sans** for clean sans-serif body text and UI labels, alongside **Amiri** for classic Arabic calligraphic headings and **Tajawal** for Arabic body copy.

```yaml
typography:
  display-lg:
    fontFamily: "Amiri"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 48px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Amiri"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Playfair Display"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Playfair Display"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.1px
  title-lg:
    fontFamily: "Playfair Display"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0.1px
  body-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0.15px
  label-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.25px
  arabic-title:
    fontFamily: "Amiri"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: 0px
  arabic-body:
    fontFamily: "Tajawal"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first single-column and 2-column book grids built on a strict **4px / 8px spatial grid**. Page horizontal margins stay at `20px` (`page-margin`) on mobile (`390px` viewport), with `16px` (`gutter-md`) between cards and `24px` (`gutter-lg`) between major sections. Bottom navigation bars reserve `80px` of safe bottom padding on scrollable content.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 32px
  page-margin: 20px
```

## Elevation & Depth

Hierarchy is expressed through **Material 3 tonal surface stepping** rather than drop shadows—especially in Dark Mode, where shadows are forbidden:

- **Level 0 (Base Canvas):** `surface` (`#121417` dark / `#F5EFE6` light) for full-screen backgrounds.
- **Level 1 (Cards, Containers & Nav Bar):** `surface-container-low` / `surface-container` (`#1C1F24` dark / `#EFE6D5` light) paired with subtle `outline-variant` (`1px`) borders where needed.
- **Level 2 (Modals, BottomSheets, Dialogs & Input Fields):** `surface-container-high` / `surface-container-highest` (`#262A31` dark / `#E2D4BC` light).

## Shapes

Material Design 3 rounded geometry balances approachability with scholarly precision: `12px` (`md`) for book covers and inputs, `16px` (`lg`) for book cards and containers, `24px` (`xl`) for modals and bottom sheets, and `9999px` (`full`) for pills, chips, and primary CTAs.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Transitions feel calm, deliberate, and tactile—like turning a heavy page. Interactive state changes respond in `120ms`, while sheets and dialogs enter smoothly over `260ms` with Material 3 emphasized deceleration.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 260ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Warm, scholarly, clear, and encouraging. Avoid bureaucratic library jargon ("Delinquent Item") in favor of helpful phrasing ("Due in 2 days", "Ready for pickup").
- **Capitalisation:** Title Case for navigation tabs and screen titles; Sentence case for body copy, helper text, and snackbars.
- **Action Labels:** Specific verb phrases ("Borrow Now", "Add to Cart", "Confirm Booking", "View All") rather than generic "Submit" or "OK".
- **Bilingual Support:** Support seamless RTL (`dir="rtl"`) and LTR (`dir="ltr"`) mirroring with logical spacing and consistent tabular numerals (`tabular-nums`) for dates, ratings, and loan counts.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`

## Do's and Don'ts

- **Do** use `#121417` (Level 0), `#1C1F24` (Level 1), and `#262A31` (Level 2) for Dark Mode surface hierarchy.
- **Do** use `#E6E8EB` for primary text and `#8B929E` for secondary text in Dark Mode.
- **Do** pair every `dark:` color utility with its `light-` counterpart so both themes remain valid.
- **Don't** use pure `#000000` backgrounds or pure `#FFFFFF` text in Dark Mode.
- **Don't** use drop shadows, glowing blurs, or neon accents in Dark Mode.
- **Don't** directly invert light mode hexes into dark mode.
