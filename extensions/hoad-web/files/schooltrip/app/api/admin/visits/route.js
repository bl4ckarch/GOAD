import { NextResponse } from 'next/server';
import { loadVisits } from '../../../../lib/visits';

export const dynamic = 'force-dynamic';

export async function GET() {
  return NextResponse.json({ visits: await loadVisits() });
}
