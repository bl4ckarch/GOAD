import { NextResponse } from 'next/server';
import { authenticate } from '../../../lib/ldap';
import { createToken, COOKIE_NAME, SESSION_SECONDS } from '../../../lib/session';

export const dynamic = 'force-dynamic';

function fail() {
  return NextResponse.json({ error: 'Invalid credentials' }, { status: 401 });
}

export async function POST(request) {
  try {
    const body = await request.json();
    const username = typeof body?.username === 'string' ? body.username.trim() : '';
    const password = typeof body?.password === 'string' ? body.password : '';
    if (!/^[A-Za-z0-9._-]{1,64}$/.test(username) || password.length < 1 || password.length > 256) {
      return fail();
    }
    const secret = process.env.SESSION_SECRET || '';
    if (!secret) return fail();
    const user = await authenticate(username, password);
    if (!user) return fail();
    const res = NextResponse.json({ ok: true });
    res.cookies.set(COOKIE_NAME, await createToken(user, secret), {
      httpOnly: true,
      sameSite: 'lax',
      path: '/',
      maxAge: SESSION_SECONDS,
    });
    return res;
  } catch {
    return fail();
  }
}
