# CookSmart website and Gemini setup

The website's ingredient screen sends recipe requests to `/api/recipe`. Run the
included Node.js server so the Gemini API key stays on the server rather than
being included in browser code.

Requirements: Node.js 18 or newer.

In PowerShell, from the `site` directory, set a **new, rotated** Gemini key in
the current terminal session and start the site:

```powershell
$env:GEMINI_API_KEY = "YOUR_ROTATED_GEMINI_API_KEY"
node .\server.js
```

Open `http://127.0.0.1:4173`. Do not open the HTML files directly with `file://`;
the recipe endpoint is served by Node. The server binds to localhost by
default. For deployment, use your host's secret manager for `GEMINI_API_KEY`
and configure the host to bind to `0.0.0.0`. Never place the key in HTML,
JavaScript, a checked-in `.env` file, or a public mobile build.

The mobile app can use this same proxy by setting
`GEMINI_API_BASE_URL=http://10.0.2.2:4173` for the Android emulator (or your
computer's LAN address for a physical device). It displays the generated
title, cook time, servings, measured ingredients, and numbered steps. Use the
deployed proxy's HTTPS URL for public releases.
