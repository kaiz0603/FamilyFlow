// Assistant proxy (docs/adr/0009): a Firebase ID token in, Gemini's SSE stream
// out. The Gemini API key lives only here, as a Worker secret.

export interface Env {
  GEMINI_API_KEY: string;
  GEMINI_MODEL: string;
  FIREBASE_PROJECT_ID: string;
  LIMITER: { limit(o: { key: string }): Promise<{ success: boolean }> };
}

interface ChatBody {
  systemInstruction: string;
  history: { fromUser: boolean; text: string }[];
  message: string;
}

type Jwk = JsonWebKey & { kid?: string };

const jwksUrl =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';
// The app keeps 50 messages; these bounds only stop abuse of the quota.
const maxBodyChars = 200_000;
const maxTurns = 60;

export default {
  fetch: (req: Request, env: Env) => handle(req, env),
};

export async function handle(
  req: Request,
  env: Env,
  now = Date.now(),
): Promise<Response> {
  if (req.method !== 'POST') return status(405);
  const token = req.headers.get('authorization')?.match(/^Bearer (.+)$/)?.[1];
  const uid = token && (await verifyIdToken(token, env.FIREBASE_PROJECT_ID, now));
  if (!uid) return status(401);
  if (!(await env.LIMITER.limit({ key: uid })).success) return status(429);
  const body = parseBody(await req.text());
  if (!body) return status(400);

  // The 18+ gate (Gemini API terms), by birth year like the app's assistantAllowed.
  const profile = await fetch(
    `https://firestore.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/databases/(default)/documents/users/${encodeURIComponent(uid)}`,
    { headers: { authorization: `Bearer ${token}` } },
  );
  if (!profile.ok) return status(profile.status === 404 ? 403 : 502);
  const fields = ((await profile.json()) as { fields?: Record<string, { integerValue?: string }> })
    .fields;
  const birthYear = Number(fields?.birthYear?.integerValue);
  if (!(new Date(now).getUTCFullYear() - birthYear >= 19)) return status(403);

  const gemini = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${env.GEMINI_MODEL}:streamGenerateContent?alt=sse`,
    {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-goog-api-key': env.GEMINI_API_KEY },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: body.systemInstruction }] },
        contents: [
          ...body.history.map((m) => ({ role: m.fromUser ? 'user' : 'model', parts: [{ text: m.text }] })),
          { role: 'user', parts: [{ text: body.message }] },
        ],
      }),
    },
  );
  if (gemini.ok) {
    // Passed through unparsed: waiting on the stream costs no CPU time.
    return new Response(gemini.body, {
      headers: { 'content-type': 'text/event-stream', 'cache-control': 'no-store' },
    });
  }
  // Status only: prompts never reach the logs.
  console.warn('gemini', gemini.status);
  if (gemini.status === 429) return status(429);
  // FAILED_PRECONDITION: the user's location (this edge) is not a Gemini API region.
  if (gemini.status === 400 && (await gemini.text()).includes('FAILED_PRECONDITION')) {
    return status(451);
  }
  return status(502);
}

function status(code: number): Response {
  return new Response(null, { status: code });
}

function parseBody(raw: string): ChatBody | undefined {
  if (raw.length > maxBodyChars) return;
  try {
    const b = JSON.parse(raw);
    const ok =
      typeof b?.systemInstruction === 'string' &&
      typeof b.message === 'string' &&
      b.message.trim() !== '' &&
      Array.isArray(b.history) &&
      b.history.length <= maxTurns &&
      b.history.every(
        (m: unknown) =>
          typeof (m as ChatBody['history'][0])?.fromUser === 'boolean' &&
          typeof (m as ChatBody['history'][0]).text === 'string',
      );
    return ok ? b : undefined;
  } catch {
    return;
  }
}

let jwks: { keys: Jwk[]; until: number } | undefined;

/** Firebase ID token checks (firebase.google.com/docs/auth/admin/verify-id-tokens).
 * Returns the uid, or undefined for any invalid token. */
export async function verifyIdToken(
  token: string,
  projectId: string,
  now: number,
): Promise<string | undefined> {
  const [h, p, s] = token.split('.');
  if (!h || !p || !s) return;
  try {
    const header = JSON.parse(text(h));
    const claims = JSON.parse(text(p));
    const sec = now / 1000;
    const skew = 60;
    if (
      header.alg !== 'RS256' ||
      claims.aud !== projectId ||
      claims.iss !== `https://securetoken.google.com/${projectId}` ||
      !(claims.exp > sec) ||
      !(claims.iat <= sec + skew) ||
      !(claims.auth_time <= sec + skew) ||
      typeof claims.sub !== 'string' ||
      claims.sub === '' ||
      claims.sub.length > 128
    ) {
      return;
    }
    if (!jwks || jwks.until < now) {
      const r = await fetch(jwksUrl);
      if (!r.ok) return;
      const maxAge = Number(r.headers.get('cache-control')?.match(/max-age=(\d+)/)?.[1] ?? 3600);
      jwks = { keys: ((await r.json()) as { keys: Jwk[] }).keys, until: now + maxAge * 1000 };
    }
    const jwk = jwks.keys.find((k) => k.kid === header.kid);
    if (!jwk) return;
    const key = await crypto.subtle.importKey(
      'jwk',
      jwk,
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      false,
      ['verify'],
    );
    const ok = await crypto.subtle.verify(
      'RSASSA-PKCS1-v1_5',
      key,
      bytes(s),
      new TextEncoder().encode(`${h}.${p}`),
    );
    return ok ? claims.sub : undefined;
  } catch {
    return;
  }
}

function bytes(b64url: string): Uint8Array {
  return Uint8Array.from(atob(b64url.replace(/-/g, '+').replace(/_/g, '/')), (c) => c.charCodeAt(0));
}

function text(b64url: string): string {
  return new TextDecoder().decode(bytes(b64url));
}
