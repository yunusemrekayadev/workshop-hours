import { execSync } from 'node:child_process';

export const fixturePassword = 'workshop-local-only';
export const fixtureEmails = ['member@example.test', 'second-member@example.test'];

export function loadLocalApi() {
  const status = execSync(
    process.env.WORKSHOP_USE_INSTALLED_CLI === '1'
      ? 'supabase status -o env'
      : 'npx --yes supabase@3.5.0 status -o env',
    {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'ignore'],
    },
  );
  const values = Object.fromEntries(
    [...status.matchAll(/^([A-Z_]+)="([^"]*)"\s*$/gm)].map(([, key, value]) => [key, value]),
  );
  const url = new URL(values.API_URL);
  if (url.protocol !== 'http:' || !['127.0.0.1', 'localhost'].includes(url.hostname) ||
      url.port !== '54321' || !values.ANON_KEY || !values.SERVICE_ROLE_KEY) {
    throw new Error('Start the local Workshop Hours Supabase stack first.');
  }

  async function request(path, { token, admin = false, method = 'GET', body, prefer } = {}) {
    if (!path.startsWith('/') || path.startsWith('//')) throw new Error('Invalid local API path.');
    const key = admin ? values.SERVICE_ROLE_KEY : values.ANON_KEY;
    const response = await fetch(new URL(path, url), {
      method,
      headers: {
        apikey: key,
        Authorization: `Bearer ${token ?? key}`,
        ...(body === undefined ? {} : { 'Content-Type': 'application/json' }),
        ...(prefer === undefined ? {} : { Prefer: prefer }),
      },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(12_000),
    });
    const bodyText = await response.text();
    return { ok: response.ok, status: response.status, body: bodyText ? JSON.parse(bodyText) : null };
  }

  async function signIn(email) {
    const response = await request('/auth/v1/token?grant_type=password', {
      method: 'POST',
      body: { email, password: fixturePassword },
    });
    if (!response.ok) {
      throw new Error(`Could not sign in with local fixture: ${response.status} (${response.body?.error_code ?? 'unknown'})`);
    }
    return response.body.access_token;
  }

  return { request, signIn, publishableKey: values.PUBLISHABLE_KEY || values.ANON_KEY };
}
