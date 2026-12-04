const express = require('express');
const bcrypt = require('bcryptjs');
const db = require('../db');
const { taoToken, requireAuth } = require('../middleware/auth');

const router = express.Router();
// Express 4 không tự bắt lỗi của hàm async, nên chuyển lỗi sang bộ xử lý lỗi chung.
const boc = (fn) => (req, res, next) => fn(req, res, next).catch(next);
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

const chuanHoaEmail = (e) => String(e || '').trim().toLowerCase();
const dangNguoiDung = (u) => ({ email: u.email, fullName: u.full_name });

// POST /auth/register  { email, password, fullName? }
router.post('/register', boc(async (req, res) => {
  const email = chuanHoaEmail(req.body.email);
  const password = String(req.body.password || '');
  const fullName = String(req.body.fullName || '').trim();

  if (!EMAIL_RE.test(email)) return res.status(400).json({ error: 'Email không hợp lệ' });
  if (password.length < 6) return res.status(400).json({ error: 'Mật khẩu tối thiểu 6 ký tự' });
  if (fullName.length > 80) return res.status(400).json({ error: 'Họ tên quá dài' });

  if (db.prepare('SELECT 1 FROM users WHERE email = ?').get(email)) {
    return res.status(409).json({ error: 'Email này đã được đăng ký' });
  }

  const hash = await bcrypt.hash(password, 10); // bcrypt tự sinh salt và nhúng vào chuỗi hash
  const info = db
    .prepare('INSERT INTO users (email, full_name, password_hash) VALUES (?, ?, ?)')
    .run(email, fullName, hash);

  const user = { id: info.lastInsertRowid, email, full_name: fullName };
  res.status(201).json({ token: taoToken(user), user: dangNguoiDung(user) });
}));

// POST /auth/login  { email, password }
router.post('/login', boc(async (req, res) => {
  const email = chuanHoaEmail(req.body.email);
  const password = String(req.body.password || '');

  const user = db.prepare('SELECT * FROM users WHERE email = ?').get(email);
  // Cùng một thông báo cho "sai email" và "sai mật khẩu" để không lộ email nào đã đăng ký.
  const dung = user && (await bcrypt.compare(password, user.password_hash));
  if (!dung) return res.status(401).json({ error: 'Email hoặc mật khẩu không đúng' });

  res.json({ token: taoToken(user), user: dangNguoiDung(user) });
}));

// GET /auth/me  (cần token) — app dùng để kiểm tra phiên đăng nhập còn hiệu lực
router.get('/me', requireAuth, (req, res) => {
  const user = db.prepare('SELECT email, full_name FROM users WHERE id = ?').get(req.user.id);
  if (!user) return res.status(401).json({ error: 'Tài khoản không còn tồn tại' });
  res.json({ user: dangNguoiDung(user) });
});

module.exports = router;
