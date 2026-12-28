# CookSmart (Flutter Android App)

4-screen dark-mode mobile culinary app built with Flutter and Gemini AI.

## Project Structure
- `lib/main.dart` — App entry point, 4-tab `NavigationBar`, and shared saved-recipe state
- `lib/theme/app_theme.dart` — Dark Charcoal (`#111113`), Obsidian Slate (`#1B1B1F`), Warm Orange (`#FF7A2F`), and White (`#FFFFFF`) theme
- `lib/models/recipe.dart` — `Recipe` and `RecipeIngredient` models
- `lib/services/gemini_service.dart` — Gemini API integration (`gemini-2.5-flash` with `gemini-2.0-flash` fallback)
- `lib/services/recipe_storage.dart` — Local persistence via `shared_preferences`
- `lib/screens/home_screen.dart` — Screen 1: Home (search, food categories, featured recipes)
- `lib/screens/ingredients_screen.dart` — Screen 2: Ingredient input & Gemini **Generate Recipe**
- `lib/screens/recipe_screen.dart` — Screen 3: Recipe result (title, cook time, servings, checkable ingredients, numbered steps, Save button)
- `lib/screens/saved_screen.dart` — Screen 4: Saved recipes 2-column grid

## Opening in Android Studio & Building an APK
1. Ensure the **Flutter SDK** is installed and configured in Android Studio (**Settings → Languages & Frameworks → Flutter**).
2. Open the `cooksmart_app` folder in Android Studio.
3. Run `flutter pub get` in the terminal (or click **Pub get** in Android Studio).
4. For local development, start the website's Gemini proxy using the setup in [`site/README.md`](../site/README.md). Run the Android emulator against the host machine's local server:
   ```bash
   flutter run --dart-define=GEMINI_API_BASE_URL=http://10.0.2.2:4173
   ```
   For a physical device, use your computer's reachable LAN address instead of `10.0.2.2`. For production, use the deployed proxy's HTTPS URL.
5. Build the Android APK with the deployed proxy URL:
   ```bash
   flutter build apk --release --dart-define=GEMINI_API_BASE_URL=https://YOUR_SERVER
   ```

The app intentionally has no built-in API key. `GEMINI_API_BASE_URL` points to the proxy, which keeps the Gemini key on the server. A direct `--dart-define=GEMINI_API_KEY=...` option remains available for local experiments only; that key is bundled into the app and can be extracted. If you previously shared or committed a key, revoke it and create a replacement.
