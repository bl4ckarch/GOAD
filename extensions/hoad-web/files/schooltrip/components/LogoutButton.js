'use client';

export default function LogoutButton() {
  async function logout() {
    try {
      await fetch('/api/logout', { method: 'POST' });
    } finally {
      window.location.href = '/login';
    }
  }
  return (
    <button type="button" className="btn btn-ghost" onClick={logout}>
      Log out
    </button>
  );
}
