// Tầng CSDL: mở file SQLite và tạo bảng nếu chưa có.
const path = require('path');
// SQLite có sẵn trong Node.js (từ bản 22.5), nên không cần cài thêm thư viện và không phải biên dịch gì.
const { DatabaseSync } = require('node:sqlite');

const db = new DatabaseSync(process.env.DB_FILE || path.join(__dirname, '..', 'kumoji.db'));
db.exec('PRAGMA journal_mode = WAL');
db.exec('PRAGMA foreign_keys = ON'); // bắt buộc bật thì khóa ngoại và ON DELETE CASCADE mới có tác dụng

db.exec(`
CREATE TABLE IF NOT EXISTS users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  email         TEXT    NOT NULL UNIQUE,
  full_name     TEXT    NOT NULL DEFAULT '',
  password_hash TEXT    NOT NULL,
  created_at    TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS personal_words (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  kanji      TEXT    NOT NULL DEFAULT '',
  kana       TEXT    NOT NULL,
  romaji     TEXT    NOT NULL DEFAULT '',
  meaning    TEXT    NOT NULL,
  created_at TEXT    NOT NULL DEFAULT (datetime('now')),
  UNIQUE (user_id, kana)
);

CREATE TABLE IF NOT EXISTS quiz_results (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id  INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  quiz_set TEXT    NOT NULL,
  score    INTEGER NOT NULL CHECK (score >= 0),
  total    INTEGER NOT NULL CHECK (total > 0),
  taken_at TEXT    NOT NULL,
  CHECK (score <= total)
);
CREATE INDEX IF NOT EXISTS idx_quiz_results_user ON quiz_results (user_id, taken_at DESC);
`);

module.exports = db;
