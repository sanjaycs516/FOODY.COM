# CookSmart — SITE.md

## 1. Core Identity
- **Project Name:** CookSmart
- **Stitch Project ID:** `13115719688258214950`
- **Mission:** A smart, dark-mode mobile culinary companion that helps home cooks discover featured recipes, turn available pantry ingredients into step-by-step recipes, and save favorites.
- **Target Audience:** Home cooks looking for fast, inspiring, distraction-free mobile recipe guidance.
- **Voice:** Warm, appetizing, clear, and concise.

## 2. Visual Language
- **Vibe:** Dark, Warm-Accented, Clean Mobile.

## 3. Architecture & File Structure
- **Root:** `site/public/`
- **Asset Flow:** Stitch generates to `.stitch/designs/{page}.html` -> Integrate & wire navigation -> `site/public/{page}.html`
- **Navigation Strategy:** Shared persistent mobile bottom navigation bar across all 4 screens (`index.html`, `ingredients.html`, `recipe.html`, `saved.html`) plus contextual CTAs (featured recipe cards -> `recipe.html`, "Cook with Pantry" & "+ New" -> `ingredients.html`, "Generate Recipe" -> `recipe.html`, saved recipe cards -> `recipe.html`).

## 4. Live Sitemap
- [x] `index.html` — Home screen (search bar, food categories, featured recipes)
- [x] `ingredients.html` — Ingredient input screen (type/add ingredients + "Generate Recipe" CTA)
- [x] `recipe.html` — Recipe result screen (recipe name, ingredients list, step-by-step instructions, Save button)
- [x] `saved.html` — Saved recipes grid

## 5. The Roadmap (Backlog)
- **High Priority:**
  - [x] Generate and integrate `index.html` (Home)
  - [x] Generate and integrate `ingredients.html` (Ingredient Input)
  - [x] Generate and integrate `recipe.html` (Recipe Result)
  - [x] Generate and integrate `saved.html` (Saved Recipes Grid)
- **Medium Priority:**
  - [x] Wire navigation across all 4 screens

## 6. Creative Freedom
- Add a shopping-list export or cooking timer overlay in future iterations if desired.
