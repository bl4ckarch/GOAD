import Header from '../../components/Header';
import { loadVisits } from '../../lib/visits';

export const dynamic = 'force-dynamic';

function VisitTable({ rows }) {
  if (rows.length === 0) return <p className="small">No visits.</p>;
  return (
    <div className="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Ref</th><th>Date</th><th>School</th><th>Group</th><th>Students</th><th>Guide</th><th>Status</th><th>Notes</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((v) => (
            <tr key={v.id}>
              <td>{v.id}</td>
              <td>{v.date}</td>
              <td>{v.school}<br /><span className="small">Contact: {v.contact}</span></td>
              <td>{v.year}</td>
              <td>{v.students}</td>
              <td>{v.guide}</td>
              <td><span className={`badge s-${v.status.toLowerCase().replace(/\s+/g, '-')}`}>{v.status}</span></td>
              <td>{v.notes}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default async function Dashboard() {
  const visits = await loadVisits();
  const today = new Date().toISOString().slice(0, 10);
  const todays = visits.filter((v) => v.date === today);
  const upcoming = visits.filter((v) => v.date > today);
  return (
    <>
      <Header authed />
      <main className="main">
        <p className="stamp">Internal</p>
        <h1>Visits dashboard</h1>
        <h2>Today ({today})</h2>
        <VisitTable rows={todays} />
        <h2>Upcoming</h2>
        <VisitTable rows={upcoming} />
      </main>
    </>
  );
}
