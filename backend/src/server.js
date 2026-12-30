import express from 'express';
import multer from 'multer';
import mysql from 'mysql2/promise';
import Razorpay from 'razorpay';
import crypto from 'node:crypto';
import fs from 'node:fs';
import { S3Client, PutObjectCommand, GetObjectCommand } from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';

const env = process.env;
const db = mysql.createPool({
  host: env.DB_HOST, port: Number(env.DB_PORT || 3306), user: env.DB_USER,
  password: env.DB_PASSWORD, database: env.DB_NAME,
  ssl: env.DB_CA ? { ca: fs.readFileSync(env.DB_CA) } : undefined
});
const s3 = new S3Client({ region: env.AWS_REGION });
const rzp = new Razorpay({ key_id: env.RAZORPAY_KEY_ID, key_secret: env.RAZORPAY_KEY_SECRET });
const app = express();

const safeEqual = (a = '', b = '') => {
  const x = Buffer.from(String(a)), y = Buffer.from(String(b));
  return x.length === y.length && crypto.timingSafeEqual(x, y);
};
const hmac = (data, secret) => crypto.createHmac('sha256', secret).update(data).digest('hex');

async function markPaid(rzpOrderId, paymentId) {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const [r] = await conn.query(
      "UPDATE orders SET status='paid', razorpay_payment_id=? WHERE razorpay_order_id=? AND status='created'",
      [paymentId, rzpOrderId]);
    if (r.affectedRows) await conn.query(
      `UPDATE products p JOIN order_items i ON i.product_id=p.id JOIN orders o ON o.id=i.order_id
       SET p.stock=p.stock-i.quantity WHERE o.razorpay_order_id=?`, [rzpOrderId]);
    await conn.commit();
  } catch (e) { await conn.rollback(); throw e; }
  finally { conn.release(); }
}

// Raw body is needed for the webhook signature, so this comes before express.json()
app.post('/api/webhook', express.raw({ type: 'application/json' }), async (req, res) => {
  if (!env.RAZORPAY_WEBHOOK_SECRET ||
      !safeEqual(req.get('x-razorpay-signature'), hmac(req.body, env.RAZORPAY_WEBHOOK_SECRET)))
    return res.sendStatus(400);
  const event = JSON.parse(req.body);
  if (event.event === 'order.paid')
    await markPaid(event.payload.order.entity.id, event.payload.payment.entity.id);
  res.sendStatus(200);
});
app.use(express.json());

app.get('/api/health', async (req, res) => { await db.query('SELECT 1'); res.json({ ok: true }); });

app.get('/api/products', async (req, res) => {
  const [rows] = await db.query('SELECT * FROM products ORDER BY id');
  for (const p of rows) p.image_url = p.image_key
    ? await getSignedUrl(s3, new GetObjectCommand({ Bucket: env.S3_BUCKET, Key: p.image_key }), { expiresIn: 3600 })
    : null;
  res.json(rows);
});

const upload = multer({ limits: { fileSize: 2 * 1024 * 1024 } });
const admin = (req, res, next) =>
  env.ADMIN_API_KEY && safeEqual(req.get('x-api-key'), env.ADMIN_API_KEY) ? next() : res.sendStatus(401);

app.post('/api/products/:id/image', admin, upload.single('image'), async (req, res) => {
  const ext = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' }[req.file?.mimetype];
  if (!ext) return res.status(400).json({ error: 'Send a jpg, png or webp image' });
  const key = `products/${Number(req.params.id)}-${Date.now()}.${ext}`;
  await s3.send(new PutObjectCommand({ Bucket: env.S3_BUCKET, Key: key, Body: req.file.buffer, ContentType: req.file.mimetype }));
  const [r] = await db.query('UPDATE products SET image_key=? WHERE id=?', [key, req.params.id]);
  res.status(r.affectedRows ? 200 : 404).json({ key });
});

app.post('/api/orders', async (req, res) => {
  const { customer = {}, items } = req.body || {};
  const { name, email, phone, address } = customer;
  if (![name, email, phone, address].every(v => typeof v === 'string' && v.trim()) ||
      !Array.isArray(items) || !items.length ||
      !items.every(i => Number.isInteger(i?.id) && Number.isInteger(i.quantity) && i.quantity > 0 && i.quantity <= 10) ||
      new Set(items.map(i => i.id)).size !== items.length)
    return res.status(400).json({ error: 'Invalid order' });

  // Prices always come from the database, never from the browser
  const [products] = await db.query('SELECT * FROM products WHERE id IN (?)', [items.map(i => i.id)]);
  const lines = items.map(i => ({ ...i, p: products.find(p => p.id === i.id) }));
  if (lines.some(l => !l.p || l.p.stock < l.quantity)) return res.status(409).json({ error: 'Out of stock' });
  const total = lines.reduce((s, l) => s + l.p.price_paise * l.quantity, 0);
  const order = await rzp.orders.create({ amount: total, currency: 'INR' });

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const [r] = await conn.query(
      'INSERT INTO orders (customer_name,email,phone,address,total_paise,razorpay_order_id) VALUES (?,?,?,?,?,?)',
      [name, email, phone, address, total, order.id]);
    await conn.query('INSERT INTO order_items (order_id,product_id,quantity,price_paise) VALUES ?',
      [lines.map(l => [r.insertId, l.id, l.quantity, l.p.price_paise])]);
    await conn.commit();
  } catch (e) { await conn.rollback(); throw e; }
  finally { conn.release(); }
  res.json({ key: env.RAZORPAY_KEY_ID, orderId: order.id, amount: total });
});

app.post('/api/verify', async (req, res) => {
  const { razorpay_order_id: o, razorpay_payment_id: p, razorpay_signature: s } = req.body || {};
  if (!o || !p || !safeEqual(s, hmac(`${o}|${p}`, env.RAZORPAY_KEY_SECRET))) return res.sendStatus(400);
  await markPaid(o, p);
  res.json({ ok: true });
});

app.listen(3000, () => console.log('API on 3000'));
