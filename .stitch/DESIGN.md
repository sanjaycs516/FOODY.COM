# CookSmart Design System

## 1. Visual Theme & Aesthetic
- **Theme:** Dark culinary studio — sleek, appetizing, high-contrast mobile UI.
- **Mood:** Warm, modern, clean, and effortless to scan while cooking.
- **Target Viewport:** Mobile (`390px` width, responsive up to `430px` centered mobile frame on desktop).

## 2. Color Palette
- **Primary Background:** `#111113` (Deep Charcoal)
- **Elevated Surface / Cards:** `#1B1B1F` (Obsidian Slate)
- **Secondary Surface / Inputs:** `#25252B` (Graphite)
- **Primary Accent:** `#FF7A2F` (Warm Tangerine Orange)
- **Accent Hover / Active:** `#FF5E14` (Vibrant Ember)
- **Soft Accent Tint:** `rgba(255, 122, 47, 0.14)`
- **Primary Text:** `#FFFFFF` (Pure White)
- **Secondary Text:** `#A1A1AA` (Cool Muted Zinc)
- **Border / Hairline:** `rgba(255, 255, 255, 0.08)`

## 3. Typography
- **Font Family:** `Plus Jakarta Sans`, `Inter`, sans-serif
- **Headings:** Bold (`700`), tight tracking (`-0.02em`)
- **Body:** Regular (`400`) & Medium (`500`), `14px`–`15px`

## 4. Component & Layout Tokens
- **Card Radius:** `18px`
- **Button / Input Radius:** `14px`
- **Pill / Chip Radius:** `9999px`
- **Bottom Navigation Bar:** Fixed bottom bar (`68px` height) with frosted dark glass (`rgba(20, 20, 24, 0.92)` + `backdrop-filter: blur(16px)`), 4 navigation items:
  1. **Home** (`index.html`)
  2. **Pantry** (`ingredients.html`)
  3. **Recipe** (`recipe.html`)
  4. **Saved** (`saved.html`)

## 5. Stitch Prompt Design System Block
```
**DESIGN SYSTEM (REQUIRED):**
- Platform: Mobile app (390px mobile viewport, clean single-column mobile layout with fixed bottom navigation bar)
- Background: Deep Charcoal (#111113), elevated cards in Obsidian Slate (#1B1B1F), inputs in Graphite (#25252B)
- Accents: Warm Orange (#FF7A2F / #FF5E14) for primary CTAs, active tabs, badges, and highlights; Pure White (#FFFFFF) for primary headings and icons; Muted Zinc (#A1A1AA) for secondary copy
- Typography: Plus Jakarta Sans / Inter, clean modern hierarchy
- Borders & Radii: Subtle 1px rgba(255,255,255,0.08) borders, 18px card radius, 14px button/input radius, pill chips
- Navigation: Persistent bottom tab bar with 4 tabs: Home (index.html), Pantry (ingredients.html), Recipe (recipe.html), Saved (saved.html)
```
