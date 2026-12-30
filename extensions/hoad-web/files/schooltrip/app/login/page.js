'use client';

import { useState } from 'react';
import Header from '../../components/Header';

export default function LoginPage() {
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);

  async function onSubmit(e) {
    e.preventDefault();
    setError('');
    setBusy(true);
    const form = new FormData(e.currentTarget);
    try {
      const res = await fetch('/api/login', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ username: form.get('username'), password: form.get('password') }),
      });
      if (res.ok) {
        window.location.href = '/dashboard';
        return;
      }
      setError('Invalid credentials');
    } catch {
      setError('Invalid credentials');
    }
    setBusy(false);
  }

  return (
    <>
      <Header />
      <main className="main narrow">
        <form className="card" onSubmit={onSubmit}>
          <p className="stamp">Restricted</p>
          <h1>Staff login</h1>
          <label htmlFor="username">Username</label>
          <input id="username" name="username" autoComplete="username" required />
          <label htmlFor="password">Password</label>
          <input id="password" name="password" type="password" autoComplete="current-password" required />
          {error && <p className="error" role="alert">{error}</p>}
          <button className="btn" type="submit" disabled={busy}>{busy ? 'Signing in...' : 'Sign in'}</button>
        </form>
      </main>
    </>
  );
}
