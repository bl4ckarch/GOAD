// Session token: user.expiry.signature (HMAC-SHA256, base64url).
// Uses Web Crypto only, so it runs in the Edge runtime (middleware) and in Node.
export const COOKIE_NAME = 'st_session';
export const SESSION_SECONDS = 8 * 60 * 60;

const enc = new TextEncoder();

function toB64Url(buf) {
  let s = '';
  const bytes = new Uint8Array(buf);
  for (let i = 0; i < bytes.length; i++) s += String.fromCharCode(bytes[i]);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function sign(payload, secret) {
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  );
  return toB64Url(await crypto.subtle.sign('HMAC', key, enc.encode(payload)));
}

function safeEqual(a, b) {
  if (a.length !== b.length) return false;
  let r = 0;
  for (let i = 0; i < a.length; i++) r |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return r === 0;
}

export async function createToken(user, secret) {
  const exp = Math.floor(Date.now() / 1000) + SESSION_SECONDS;
  const payload = `${user}.${exp}`;
  return `${payload}.${await sign(payload, secret)}`;
}

// Returns the user name when the token is valid, otherwise null.
export async function verifyToken(token, secret) {
  try {
    if (!token || !secret) return null;
    const last = token.lastIndexOf('.');
    const prev = token.lastIndexOf('.', last - 1);
    if (last < 1 || prev < 1) return null;
    const payload = token.slice(0, last);
    const sig = token.slice(last + 1);
    const user = token.slice(0, prev);
    const exp = Number(token.slice(prev + 1, last));
    if (!user || !Number.isFinite(exp) || exp < Date.now() / 1000) return null;
    const expected = await sign(payload, secret);
    return safeEqual(sig, expected) ? user : null;
  } catch {
    return null;
  }
}
