'use client';

import { useEffect, useState } from 'react';
import Header from '../../../components/Header';

export default function Settings() {
  const [cfg, setCfg] = useState(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    fetch('/api/admin/ldap')
      .then((r) => (r.ok ? r.json() : Promise.reject()))
      .then(setCfg)
      .catch(() => setFailed(true));
  }, []);

  return (
    <>
      <Header authed />
      <main className="main">
        <p className="stamp">Internal</p>
        <h1>Directory integration</h1>
        <p className="lead">Visitor accounts are validated against the corporate directory.</p>
        {failed && <p className="error">Unable to load the settings.</p>}
        {!cfg && !failed && <p className="small">Loading...</p>}
        {cfg && (
          <dl className="settings">
            <dt>Server URL</dt><dd>{cfg.url}</dd>
            <dt>Base DN</dt><dd>{cfg.baseDn}</dd>
            <dt>Bind account</dt><dd>{cfg.bindDn}</dd>
            <dt>Bind password</dt>
            <dd>
              <span className="mask">••••••••</span>
              <span className="small"> Stored securely</span>
            </dd>
            <dt>Domain</dt><dd>{cfg.domain}</dd>
            <dt>Last sync</dt><dd>{cfg.lastSync}</dd>
          </dl>
        )}
      </main>
    </>
  );
}
