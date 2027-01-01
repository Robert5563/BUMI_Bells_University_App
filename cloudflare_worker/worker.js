/**
 * BUMI Notification Worker
 *
 * Deploy steps (browser only, no CLI needed):
 * 1. Go to https://dash.cloudflare.com → Workers & Pages → Create → Worker
 * 2. Paste this file, click Deploy
 * 3. Go to Settings → Variables → Add the three secrets below:
 *      FCM_PROJECT_ID   → your Firebase project ID  (e.g. bells-uni-info-app)
 *      FCM_CLIENT_EMAIL → service_account JSON "client_email" field
 *      FCM_PRIVATE_KEY  → service_account JSON "private_key" field  (the full -----BEGIN… block)
 * 4. Copy the worker URL (e.g. https://bumi-notif.your-name.workers.dev)
 *    and paste it into lib/services/notification_api_service.dart in the Flutter app.
 */

export default {
  async fetch(request, env) {
    // Health check
    if (request.method === 'GET') {
      return new Response('BUMI notification worker running', { status: 200 });
    }

    if (request.method !== 'POST') {
      return new Response('Method not allowed', { status: 405 });
    }

    try {
      const { topic, title, body, data } = await request.json();
      if (!topic || !title) {
        return new Response('Missing topic or title', { status: 400 });
      }

      const accessToken = await getAccessToken(env.FCM_CLIENT_EMAIL, env.FCM_PRIVATE_KEY);

      const fcmRes = await fetch(
        `https://fcm.googleapis.com/v1/projects/${env.FCM_PROJECT_ID}/messages:send`,
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${accessToken}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            message: {
              topic,
              notification: { title, body: body ?? '' },
              data: data ?? {},
              android: {
                notification: { channel_id: 'bumi_channel', priority: 'high' },
              },
              apns: {
                payload: { aps: { sound: 'default' } },
              },
            },
          }),
        },
      );

      if (!fcmRes.ok) {
        const err = await fcmRes.text();
        console.error('FCM error:', err);
        return new Response('FCM error', { status: 502 });
      }

      return new Response('OK', { status: 200 });
    } catch (e) {
      console.error('Worker error:', e);
      return new Response('Internal error', { status: 500 });
    }
  },
};

// ─── FCM auth: sign a JWT with the service-account private key ────────────────

async function getAccessToken(clientEmail, privateKeyPem) {
  const now = Math.floor(Date.now() / 1000);

  const header = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const payload = b64url(
    JSON.stringify({
      iss: clientEmail,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    }),
  );

  const signingInput = `${header}.${payload}`;

  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToBuffer(privateKeyPem),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );

  const sig = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(signingInput),
  );

  const jwt = `${signingInput}.${b64urlBuf(sig)}`;

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`,
  });

  const { access_token } = await res.json();
  return access_token;
}

function b64url(str) {
  return btoa(unescape(encodeURIComponent(str)))
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=/g, '');
}

function b64urlBuf(buf) {
  let binary = '';
  new Uint8Array(buf).forEach((b) => (binary += String.fromCharCode(b)));
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '');
}

function pemToBuffer(pem) {
  const b64 = pem
    .replace(/-----BEGIN PRIVATE KEY-----/, '')
    .replace(/-----END PRIVATE KEY-----/, '')
    .replace(/\s/g, '');
  const binary = atob(b64);
  const buf = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) buf[i] = binary.charCodeAt(i);
  return buf.buffer;
}
