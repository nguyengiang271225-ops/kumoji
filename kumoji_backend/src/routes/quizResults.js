const express = require('express');
const db = require('../db');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth);

const dangKetQua = (r) => ({
  id: r.id,
  quizSet: r.quiz_set,
  score: r.score,
  total: r.total,
  takenAt: r.taken_at,
});

// POST /quiz-results  { quizSet, score, total, takenAt? }
router.post('/', (req, res) => {
  const quizSet = String(req.body.quizSet || '').trim();
  const { score, total } = req.body;

  if (!quizSet || quizSet.length > 100) return res.status(400).json({ error: 'Tên bộ đề không hợp lệ' });
  if (!Number.isInteger(score) || !Number.isInteger(total) || total <= 0 || score < 0 || score > total) {
    return res.status(400).json({ error: 'Điểm hoặc tổng số câu không hợp lệ' });
  }

  const thoiGian = req.body.takenAt && !Number.isNaN(Date.parse(req.body.takenAt))
    ? new Date(req.body.takenAt).toISOString()
    : new Date().toISOString();

  const info = db
    .prepare('INSERT INTO quiz_results (user_id, quiz_set, score, total, taken_at) VALUES (?, ?, ?, ?, ?)')
    .run(req.user.id, quizSet, score, total, thoiGian);
  const row = db.prepare('SELECT * FROM quiz_results WHERE id = ?').get(info.lastInsertRowid);
  res.status(201).json(dangKetQua(row));
});

// GET /quiz-results — các lần làm bài của người đăng nhập, mới nhất trước (tối đa 100)
router.get('/', (req, res) => {
  const rows = db
    .prepare('SELECT * FROM quiz_results WHERE user_id = ? ORDER BY taken_at DESC, id DESC LIMIT 100')
    .all(req.user.id);
  res.json(rows.map(dangKetQua));
});

module.exports = router;
