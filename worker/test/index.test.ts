import assert from 'node:assert/strict';
import { beforeEach, test } from 'node:test';

import { type Env, handle } from '../src/index.ts';

const project = 'familyflow-dev-kz';
const now = Date.UTC(2026, 11, 6);
const sec = now / 1000;

const keys = await crypto.subtle.generateKey(
  { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
  true,
  ['sign', 'verify'],
);
const jwk = { ...(await crypto.subtle.exportKey('jwk', keys.publicKey)), kid: 'k1' };

const b64 = (s: string | Uint8Array) =>
  Buffer.from(s).toString('base64').replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');

async function idToken(claims: Record<string, unknown> = {}, kid = 'k1') {
  const h = b64(JSON.stringify({ alg: 'RS256', kid }));
  const p = b64(
    JSON.stringify({
      aud: project,
      iss: `https://securetoken.google.com/${project}`,
      sub: 'uid1',
      iat: sec - 10,
      auth_time: sec - 10,
      exp: sec + 3000,
      ...claims,
    }),
  );
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', keys.privateKey, new TextEncoder().encode(`${h}.${p}`));
  return `${h}.${p}.${b64(new Uint8Array(sig))}`;
}

let birthYear: number | null;
let gemini: Response;
let limited: boolean;
let geminiBody: any;

beforeEach(() => {
  birthYear = 2000;
  gemini = new Response('data: {"candidates":[]}\n\n', { headers: { 'content-type': 'text/event-stream' } });
  limited = false;
  geminiBody = undefined;
  globalThis.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = String(input);
    if (url.includes('securetoken')) return Response.json({ keys: [jwk] });
    if (url.includes('firestore')) {
      assert.match(url, /users\/uid1$/);
      return birthYear === null
        ? new Response(null, { status: 404 })
        : Response.json({ fields: { birthYear: { integerValue: String(birthYear) } } });
    }
    assert.match(url, /models\/gemini-test:streamGenerateContent\?alt=sse$/);
    assert.equal((init?.headers as Record<string, string>)['x-goog-api-key'], 'secret');
    geminiBody = JSON.parse(String(init?.body));
    return gemini;
  };
});

const env: Env = {
  GEMINI_API_KEY: 'secret',
  GEMINI_MODEL: 'gemini-test',
  FIREBASE_PROJECT_ID: project,
  LIMITER: { limit: async () => ({ success: !limited }) },
};

const body = { systemInstruction: 'be kind', history: [{ fromUser: true, text: 'a' }, { fromUser: false, text: 'b' }], message: 'c' };

async function call(token: string | null, b: unknown = body) {
  const headers: Record<string, string> = token ? { authorization: `Bearer ${token}` } : {};
  return handle(new Request('https://w/', { method: 'POST', headers, body: JSON.stringify(b) }), env, now);
}

test('a valid adult gets the Gemini stream, built from the chat', async () => {
  const r = await call(await idToken());
  assert.equal(r.status, 200);
  assert.equal(r.headers.get('content-type'), 'text/event-stream');
  assert.equal(await r.text(), 'data: {"candidates":[]}\n\n');
  assert.deepEqual(geminiBody, {
    systemInstruction: { parts: [{ text: 'be kind' }] },
    contents: [
      { role: 'user', parts: [{ text: 'a' }] },
      { role: 'model', parts: [{ text: 'b' }] },
      { role: 'user', parts: [{ text: 'c' }] },
    ],
  });
});

test('bad or missing tokens are 401', async () => {
  assert.equal((await call(null)).status, 401);
  assert.equal((await call('x.y.z')).status, 401);
  assert.equal((await call(await idToken({ aud: 'other' }))).status, 401);
  assert.equal((await call(await idToken({ iss: 'https://evil' }))).status, 401);
  assert.equal((await call(await idToken({ exp: sec - 1 }))).status, 401);
  assert.equal((await call(await idToken({ sub: '' }))).status, 401);
  assert.equal((await call(await idToken({}, 'unknown-kid'))).status, 401);
  const t = await idToken();
  assert.equal((await call(t.slice(0, -4) + 'AAAA')).status, 401);
});

test('the 18+ gate uses the birth year from Firestore', async () => {
  birthYear = 2007; // 19 by year in 2026
  assert.equal((await call(await idToken())).status, 200);
  birthYear = 2008;
  assert.equal((await call(await idToken())).status, 403);
  birthYear = null;
  assert.equal((await call(await idToken())).status, 403);
});

test('rate limit and bad bodies are refused before Gemini', async () => {
  limited = true;
  assert.equal((await call(await idToken())).status, 429);
  limited = false;
  assert.equal((await call(await idToken(), { ...body, message: ' ' })).status, 400);
  assert.equal((await call(await idToken(), { ...body, history: [{ fromUser: 'yes', text: 'a' }] })).status, 400);
  assert.equal(geminiBody, undefined);
});

test('Gemini errors map to quota, region and upstream', async () => {
  gemini = new Response('{}', { status: 429 });
  assert.equal((await call(await idToken())).status, 429);
  gemini = new Response('{"error":{"status":"FAILED_PRECONDITION"}}', { status: 400 });
  assert.equal((await call(await idToken())).status, 451);
  gemini = new Response('{}', { status: 500 });
  assert.equal((await call(await idToken())).status, 502);
});
