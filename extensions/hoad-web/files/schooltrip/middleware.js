import { NextResponse } from 'next/server';
import { verifyToken, COOKIE_NAME } from './lib/session';

// The only authentication check in the whole portal lives here.
export async function middleware(request) {
  const token = request.cookies.get(COOKIE_NAME)?.value;
  const user = await verifyToken(token, process.env.SESSION_SECRET || '');
  if (user) {
    return NextResponse.next();
  }
  if (request.nextUrl.pathname.startsWith('/api/')) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }
  // Build the redirect from the public host (nginx forwards Host and X-Forwarded-Proto).
  const host = request.headers.get('x-forwarded-host') || request.headers.get('host') || request.nextUrl.host;
  const proto = request.headers.get('x-forwarded-proto') || 'http';
  return NextResponse.redirect(new URL('/login', `${proto}://${host}`), 307);
}

export const config = {
  matcher: ['/dashboard/:path*', '/api/admin/:path*'],
};
