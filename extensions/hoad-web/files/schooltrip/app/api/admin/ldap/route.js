import { NextResponse } from 'next/server';
import { ldapConfig } from '../../../../lib/config';

export const dynamic = 'force-dynamic';

export async function GET() {
  const cfg = ldapConfig();
  const lastSync = new Date();
  lastSync.setHours(6, 0, 0, 0);
  return NextResponse.json({
    url: cfg.url,
    baseDn: cfg.baseDn,
    bindDn: cfg.bindDn,
    bindPassword: cfg.bindPassword,
    domain: cfg.domain,
    lastSync: lastSync.toISOString(),
  });
}
