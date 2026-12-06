# Assistant Worker

Cloudflare Worker between the app and the Gemini API (ADR 0009 in the local docs). It checks the Firebase ID token, the 18+ birth year and a per-user rate limit, then streams Gemini's reply. The Gemini API key is a Worker secret only.

```bash
npm ci
npm test            # node:test, no network
npm run check       # TypeScript
npx wrangler secret put GEMINI_API_KEY --env dev   # owner, once per env
npm run deploy:dev  # or deploy:prod
npx wrangler tail --env dev                        # logs: Gemini status codes only
```

Responses: 200 SSE stream, 401 bad token, 403 under 18 or no profile, 429 rate limit or Gemini quota, 451 region not supported by Gemini, 502 other upstream errors.
