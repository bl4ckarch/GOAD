import { readFile } from 'node:fs/promises';
import path from 'node:path';

// dayOffset in visits.json is relative to today, so the demo data never goes stale.
export async function loadVisits() {
  const raw = await readFile(path.join(process.cwd(), 'data', 'visits.json'), 'utf8');
  const list = JSON.parse(raw);
  const base = new Date();
  base.setHours(12, 0, 0, 0);
  return list
    .map((v) => {
      const d = new Date(base.getTime() + v.dayOffset * 86400000);
      return { ...v, date: d.toISOString().slice(0, 10) };
    })
    .sort((a, b) => a.date.localeCompare(b.date));
}
