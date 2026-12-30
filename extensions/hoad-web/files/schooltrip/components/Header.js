import Link from 'next/link';
import Jumpsuit from './Jumpsuit';
import LogoutButton from './LogoutButton';

export default function Header({ authed = false }) {
  return (
    <header className="header">
      <Link href="/" className="brand">
        <Jumpsuit size={26} />
        <span>
          <strong>The Mint</strong>
          <small>School Trip Visits</small>
        </span>
      </Link>
      <nav className="nav">
        {authed ? (
          <>
            <Link href="/dashboard">Visits</Link>
            <Link href="/dashboard/settings">Settings</Link>
            <LogoutButton />
          </>
        ) : (
          <Link href="/login" className="btn">Staff login</Link>
        )}
      </nav>
    </header>
  );
}
