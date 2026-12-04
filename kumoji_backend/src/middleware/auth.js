// Kiểm tra JWT ở backend: mọi route cần đăng nhập đều đi qua requireAuth.
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'kumoji-dev-secret-hay-doi-khi-trien-khai';
const JWT_EXPIRES_IN = '7d';

function taoToken(user) {
  return jwt.sign({ email: user.email }, JWT_SECRET, {
    subject: String(user.id),
    expiresIn: JWT_EXPIRES_IN,
  });
}

function requireAuth(req, res, next) {
  const [scheme, token] = (req.headers.authorization || '').split(' ');
  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ error: 'Thiếu token đăng nhập' });
  }
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    // Id người dùng lấy từ token đã ký, không bao giờ tin id do client gửi lên.
    req.user = { id: Number(payload.sub), email: payload.email };
    next();
  } catch (_) {
    return res.status(401).json({ error: 'Token không hợp lệ hoặc đã hết hạn' });
  }
}

module.exports = { taoToken, requireAuth };
