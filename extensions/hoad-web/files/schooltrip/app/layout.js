import './globals.css';
import Footer from '../components/Footer';

export const metadata = {
  title: 'School Trip Visits | The Mint',
  description: 'Guided school visits to The Mint banknote printing works.',
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <div className="page">{children}</div>
        <Footer />
      </body>
    </html>
  );
}
