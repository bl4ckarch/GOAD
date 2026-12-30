import { Client, EqualityFilter } from 'ldapts';
import { ldapConfig } from './config';

// Returns the canonical user name on success, otherwise null. Never throws.
export async function authenticate(username, password) {
  const cfg = ldapConfig();
  if (!cfg.url || !cfg.baseDn || !cfg.bindDn) return null;
  const opts = { url: cfg.url, timeout: 8000, connectTimeout: 5000 };
  const svc = new Client(opts);
  const usr = new Client(opts);
  try {
    await svc.bind(cfg.bindDn, cfg.bindPassword);
    const { searchEntries } = await svc.search(cfg.baseDn, {
      scope: 'sub',
      filter: new EqualityFilter({ attribute: 'sAMAccountName', value: username }),
      attributes: ['sAMAccountName'],
      sizeLimit: 2,
    });
    if (searchEntries.length !== 1) return null;
    await usr.bind(searchEntries[0].dn, password);
    return username;
  } catch {
    return null;
  } finally {
    try { await svc.unbind(); } catch {}
    try { await usr.unbind(); } catch {}
  }
}
