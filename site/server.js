'use strict';
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const publicDirectory = path.join(__dirname, 'public');
const maxRequestBytes = 16 * 1024;
const models = ['gemini-2.5-flash', 'gemini-2.0-flash'];
const mimeTypes = {
  '.css': 'text/css; charset=utf-8',
  '.html': 'text/html; charset=utf-8',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
};
function sendJson(response, statusCode, payload) {
  response.writeHead(statusCode, {
    'Cache-Control': 'no-store',
    'Content-Type': 'application/json; charset=utf-8',
    'X-Content-Type-Options': 'nosniff',
  });
  response.end(JSON.stringify(payload));
}
async function readJsonBody(request) {
  const chunks = [];
  let size = 0;
  for await (const chunk of request) {
    size += chunk.length;
    if (size > maxRequestBytes) {
      const error = new Error('Request body is too large.');
      error.statusCode = 413;
      throw error;
    }
    chunks.push(chunk);
  }
  try {
    return JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    const error = new Error('Request body must be valid JSON.');
    error.statusCode = 400;
    throw error;
  }
}
function validateRequest(body) {
  if (!body || !Array.isArray(body.ingredients)) {
    throw Object.assign(new Error('Add at least one ingredient.'), { statusCode: 400 });
  }
  const ingredients = body.ingredients
    .filter((item) => typeof item === 'string')
    .map((item) => item.trim())
    .filter(Boolean);
  if (ingredients.length === 0 || ingredients.length > 20 ||
      ingredients.some((item) => item.length > 80)) {
    throw Object.assign(new Error('Add between 1 and 20 valid ingredients.'), {
      statusCode: 400,
    });
  }
  const preference = (value, fallback) =>
    typeof value === 'string' && value.trim()
      ? value.trim().slice(0, 40)
      : fallback;

  return {
    ingredients,
    cookTimePref: preference(body.cookTimePref, 'Any'),
    dietPref: preference(body.dietPref, 'Balanced'),
  };
}

function buildPrompt({ ingredients, cookTimePref, dietPref }) {
  return `Create a unique, practical recipe using these primary ingredients: ${ingredients.join(', ')}.
Preferences: cook time "${cookTimePref}", diet "${dietPref}".
Respect the diet preference and use common pantry ingredients only when needed.
Return ONLY valid JSON matching this schema:
{
  "title": "Recipe name",
  "category": "Dinner",
  "cookTime": "25 mins",
  "servings": "2 servings",
  "difficulty": "Easy",
  "calories": "420 kcal",
  "ingredients": [
    { "name": "Ingredient name", "quantity": "Amount and unit" }
  ],
  "steps": [
    "Clear step 1 instruction.",
    "Clear step 2 instruction."
  ]
}`;
}

function parseRecipe(rawText) {
  const cleaned = rawText
    .replace(/^```json\s*/i, '')
    .replace(/```\s*$/i, '')
    .trim();

  let recipe;
  try {
    recipe = JSON.parse(cleaned);
  } catch {
    throw Object.assign(new Error('Gemini returned an unreadable recipe. Please try again.'), {
      statusCode: 502,
    });
  }

  const ingredients = Array.isArray(recipe.ingredients)
    ? recipe.ingredients
        .filter((item) => item && typeof item.name === 'string' && item.name.trim())
        .map((item) => ({
          name: item.name.trim(),
          quantity: typeof item.quantity === 'string' ? item.quantity.trim() : '',
        }))
    : [];
  const steps = Array.isArray(recipe.steps)
    ? recipe.steps.filter((step) => typeof step === 'string' && step.trim())
    : [];

  if (typeof recipe.title !== 'string' || !recipe.title.trim() ||
      typeof recipe.cookTime !== 'string' || !recipe.cookTime.trim() ||
      typeof recipe.servings !== 'string' || !recipe.servings.trim() ||
      ingredients.length === 0 || steps.length === 0) {
    throw Object.assign(new Error('Gemini returned an incomplete recipe. Please try again.'), {
      statusCode: 502,
    });
  }

  return {
    title: recipe.title.trim(),
    category: typeof recipe.category === 'string' ? recipe.category : 'AI Chef',
    cookTime: recipe.cookTime.trim(),
    servings: recipe.servings.trim(),
    difficulty: typeof recipe.difficulty === 'string' ? recipe.difficulty : '',
    calories: typeof recipe.calories === 'string' ? recipe.calories : '',
    ingredients,
    steps,
  };
}

function geminiError(response, body) {
  const detail = body.toLowerCase();
  if (response.status === 403 && detail.includes('free tier is not available')) {
    return 'Gemini requires billing for this Google Cloud project. Enable billing for the project linked to your API key.';
  }
  if (response.status === 403) {
    return 'Gemini denied access. Check that the server API key is valid and the Gemini API is enabled.';
  }
  if (response.status === 429) {
    return 'Gemini quota or rate limit reached. Please try again later.';
  }
  return `Gemini could not generate a recipe (HTTP ${response.status}). Please try again.`;
}

async function generateRecipe(requestData, apiKey, fetchImpl) {
  let lastError;
  for (const model of models) {
    const response = await fetchImpl(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey,
        },
        body: JSON.stringify({
          contents: [{ parts: [{ text: buildPrompt(requestData) }] }],
          generationConfig: {
            responseMimeType: 'application/json',
            temperature: 0.9,
          },
        }),
      },
    );

    if (response.ok) {
      const data = await response.json();
      const rawText = data.candidates?.[0]?.content?.parts?.[0]?.text;
      if (typeof rawText !== 'string' || !rawText.trim()) {
        throw Object.assign(new Error('Gemini returned no recipe. Please try again.'), {
          statusCode: 502,
        });
      }
      return parseRecipe(rawText);
    }

    const body = await response.text();
    lastError = Object.assign(new Error(geminiError(response, body)), {
      statusCode: 502,
    });
    if (response.status !== 404) break;
  }

  throw lastError || Object.assign(new Error('Failed to generate a recipe.'), {
    statusCode: 502,
  });
}

function createServer({
  apiKey = process.env.GEMINI_API_KEY || '',
  fetchImpl = globalThis.fetch,
} = {}) {
  return http.createServer(async (request, response) => {
    const url = new URL(request.url, 'http://localhost');

    if (url.pathname === '/api/health' && request.method === 'GET') {
      sendJson(response, 200, { ok: true, geminiConfigured: Boolean(apiKey.trim()) });
      return;
    }

    if (url.pathname === '/api/recipe') {
      if (request.method !== 'POST') {
        sendJson(response, 405, { error: 'Use POST to generate a recipe.' });
        return;
      }
      if (!apiKey.trim()) {
        sendJson(response, 503, {
          error: 'Gemini is not configured on the server. Set GEMINI_API_KEY and restart it.',
        });
        return;
      }

      try {
        const recipeRequest = validateRequest(await readJsonBody(request));
        const recipe = await generateRecipe(recipeRequest, apiKey.trim(), fetchImpl);
        sendJson(response, 200, recipe);
      } catch (error) {
        if (error.name === 'TypeError' && error.message.includes('fetch')) {
          sendJson(response, 502, { error: 'Could not connect to Gemini. Please try again.' });
          return;
        }
        sendJson(response, error.statusCode || 502, {
          error: error.message || 'Recipe generation failed. Please try again.',
        });
      }
      return;
    }

    if (request.method !== 'GET' && request.method !== 'HEAD') {
      sendJson(response, 405, { error: 'Method not allowed.' });
      return;
    }

    let pathname;
    try {
      pathname = decodeURIComponent(url.pathname);
    } catch {
      sendJson(response, 400, { error: 'Invalid URL path.' });
      return;
    }
    const relativePath = pathname === '/' ? 'index.html' : pathname.slice(1);
    let filePath = path.resolve(publicDirectory, relativePath);
    if (filePath !== publicDirectory && !filePath.startsWith(publicDirectory + path.sep)) {
      sendJson(response, 404, { error: 'Not found.' });
      return;
    }

    let stats;
    try {
      stats = await fs.promises.stat(filePath);
      if (stats.isDirectory()) {
        filePath = path.join(filePath, 'index.html');
        stats = await fs.promises.stat(filePath);
      }
    } catch {
      sendJson(response, 404, { error: 'Not found.' });
      return;
    }

    const contentType = mimeTypes[path.extname(filePath).toLowerCase()] ||
      'application/octet-stream';
    response.writeHead(200, {
      'Content-Length': stats.size,
      'Content-Type': contentType,
      'X-Content-Type-Options': 'nosniff',
    });
    if (request.method === 'HEAD') {
      response.end();
    } else {
      fs.createReadStream(filePath).pipe(response);
    }
  });
}

if (require.main === module) {
  const port = Number(process.env.PORT || 4173);
  const host = process.env.HOST || '127.0.0.1';
  createServer().listen(port, host, () => {
    console.log(`CookSmart site ready at http://${host}:${port}`);
  });
}

module.exports = { createServer };
