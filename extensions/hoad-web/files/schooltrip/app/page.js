import Header from '../components/Header';
import Jumpsuit from '../components/Jumpsuit';

export default function Home() {
  return (
    <>
      <Header />
      <main className="main">
        <section className="hero">
          <div>
            <p className="stamp">Visitor Services</p>
            <h1>School Trip Visits</h1>
            <p className="lead">
              Guided tours of The Mint banknote printing works for schools and colleges.
              See the presses, the paper and the people behind every note.
            </p>
            <ul className="facts">
              <li>Ages 12 and over</li>
              <li>Groups of 15 to 40 students</li>
              <li>Tours run Monday to Friday, 90 minutes</li>
            </ul>
            <p className="small">Bookings are handled by our visitor services team. Staff and guides, please log in.</p>
          </div>
          <div className="hero-art">
            <Jumpsuit size={150} />
          </div>
        </section>
      </main>
    </>
  );
}
