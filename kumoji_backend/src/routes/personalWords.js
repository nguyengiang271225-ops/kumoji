const express = require('express');
const db = require('../db');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth); // tất cả route bên dưới đều cần token

const MAX_KANA = 40;

const dangTu = (r) => ({
  id: r.id,
  kanji: r.kanji,
  kana: r.kana,
  romaji: r.romaji,
  meaning: r.meaning,
});

// Kiểm tra dữ liệu, trả về { loi } hoặc { gia_tri } đã được cắt khoảng trắng.
function kiemTra(body) {
  const kanji = String(body.kanji || '').trim();
  const kana = String(body.kana || '').trim();
  const romaji = String(body.romaji || '').trim();
  const meaning = String(body.meaning || '').trim();

  if (!kana) return { loi: 'Vui lòng nhập cách đọc (kana)' };
  if (!meaning) return { loi: 'Vui lòng nhập nghĩa' };
  if (kana.length > MAX_KANA) return { loi: `Cách đọc tối đa ${MAX_KANA} ký tự` };
  if (kanji.length > MAX_KANA || romaji.length > MAX_KANA * 2) return { loi: 'Dữ liệu quá dài' };
  if (meaning.length > MAX_KANA * 2) return { loi: 'Nghĩa quá dài' };
  return { giaTri: { kanji, kana, romaji, meaning } };
}

function layId(req, res) {
  const id = Number(req.params.id);
  if (!Number.isInteger(id) || id <= 0) {
    res.status(400).json({ error: 'Mã từ không hợp lệ' });
    return null;
  }
  return id;
}

// 2067 là mã lỗi SQLite cho vi phạm ràng buộc UNIQUE (user_id, kana).
const laLoiTrung = (e) => e && e.errcode === 2067;

// GET /personal-words — chỉ trả về từ của người đang đăng nhập
router.get('/', (req, res) => {
  const rows = db
    .prepare('SELECT * FROM personal_words WHERE user_id = ? ORDER BY id DESC')
    .all(req.user.id);
  res.json(rows.map(dangTu));
});

// POST /personal-words
router.post('/', (req, res) => {
  const { loi, giaTri } = kiemTra(req.body);
  if (loi) return res.status(400).json({ error: loi });
  try {
    const info = db
      .prepare('INSERT INTO personal_words (user_id, kanji, kana, romaji, meaning) VALUES (?, ?, ?, ?, ?)')
      .run(req.user.id, giaTri.kanji, giaTri.kana, giaTri.romaji, giaTri.meaning);
    const row = db.prepare('SELECT * FROM personal_words WHERE id = ?').get(info.lastInsertRowid);
    res.status(201).json(dangTu(row));
  } catch (e) {
    if (laLoiTrung(e)) return res.status(409).json({ error: 'Từ này đã có trong danh sách' });
    throw e;
  }
});

// PUT /personal-words/:id
router.put('/:id', (req, res) => {
  const id = layId(req, res);
  if (id === null) return;
  const { loi, giaTri } = kiemTra(req.body);
  if (loi) return res.status(400).json({ error: loi });
  try {
    // WHERE có cả user_id: sửa từ của người khác thì không khớp dòng nào => 404.
    const info = db
      .prepare('UPDATE personal_words SET kanji = ?, kana = ?, romaji = ?, meaning = ? WHERE id = ? AND user_id = ?')
      .run(giaTri.kanji, giaTri.kana, giaTri.romaji, giaTri.meaning, id, req.user.id);
    if (info.changes === 0) return res.status(404).json({ error: 'Không tìm thấy từ cần sửa' });
    const row = db.prepare('SELECT * FROM personal_words WHERE id = ?').get(id);
    res.json(dangTu(row));
  } catch (e) {
    if (laLoiTrung(e)) return res.status(409).json({ error: 'Từ này đã có trong danh sách' });
    throw e;
  }
});

// DELETE /personal-words/:id
router.delete('/:id', (req, res) => {
  const id = layId(req, res);
  if (id === null) return;
  const info = db.prepare('DELETE FROM personal_words WHERE id = ? AND user_id = ?').run(id, req.user.id);
  if (info.changes === 0) return res.status(404).json({ error: 'Không tìm thấy từ cần xóa' });
  res.status(204).end();
});

module.exports = router;
