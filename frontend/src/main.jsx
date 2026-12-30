import { useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';
import './style.css';
const rs = p => '₹' + (p / 100).toFixed(2);

function App() {
  const [products, setProducts] = useState([]);
  const [cart, setCart] = useState({});
  const [msg, setMsg] = useState('');
  const [busy, setBusy] = useState(false);
  useEffect(() => {
    fetch('/api/products').then(r => r.ok ? r.json() : Promise.reject())
      .then(setProducts).catch(() => setMsg('Could not load products'));
  }, []);
  const add = (id, n) => setCart(c => {
    const q = Math.min(10, (c[id] || 0) + n), next = { ...c, [id]: q };
    if (q <= 0) delete next[id];
    return next;
  });
  const lines = products.filter(p => cart[p.id]);
  const total = lines.reduce((s, p) => s + p.price_paise * cart[p.id], 0);
  const post = (url, body) => fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });

  async function checkout(e) {
    e.preventDefault();
    setBusy(true); setMsg('');
    try {
      const customer = Object.fromEntries(new FormData(e.target));
      const res = await post('/api/orders', { customer, items: lines.map(p => ({ id: p.id, quantity: cart[p.id] })) });
      if (!res.ok) throw new Error();
      const o = await res.json();
      new window.Razorpay({
        key: o.key, order_id: o.orderId, amount: o.amount, currency: 'INR', name: 'Vitmio',
        prefill: { name: customer.name, email: customer.email, contact: customer.phone },
        handler: async pay => {
          const v = await post('/api/verify', pay);
          if (v.ok) { setCart({}); setMsg('Payment successful. Thank you!'); }
          else setMsg('Payment could not be verified. Please contact support.');
        }
      }).open();
    } catch { setMsg('Checkout failed. Please try again.'); }
    finally { setBusy(false); }
  }

  return <>
    <header><h1>Vitmio</h1><p>Skin care and hair care</p></header>
    <main>
      {msg && <p role="status"><b>{msg}</b></p>}
      <section className="grid">{products.map(p => <article key={p.id}>
        {p.image_url ? <img src={p.image_url} alt={p.name} /> : <div className="ph">{p.name}</div>}
        <small>{p.category}</small><h3>{p.name}</h3><p>{rs(p.price_paise)}</p>
        <button disabled={p.stock < 1} onClick={() => add(p.id, 1)}>{p.stock < 1 ? 'Sold out' : 'Add to cart'}</button>
      </article>)}</section>
      {lines.length > 0 && <section>
        <h2>Cart</h2>
        {lines.map(p => <p key={p.id}>{p.name} × {cart[p.id]} <button onClick={() => add(p.id, -1)}>−</button> <button onClick={() => add(p.id, 1)}>+</button></p>)}
        <h3>Total {rs(total)}</h3>
        <form onSubmit={checkout}>
          <input name="name" placeholder="Name" required />
          <input name="email" type="email" placeholder="Email" required />
          <input name="phone" type="tel" placeholder="Phone" required />
          <textarea name="address" placeholder="Delivery address" required />
          <button disabled={busy}>Pay now</button>
        </form>
      </section>}
    </main>
    <footer>© Vitmio Pharmaceuticals</footer>
  </>;
}
createRoot(document.getElementById('root')).render(<App />);
