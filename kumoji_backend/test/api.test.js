// Kiểm thử RESTful API của Kumoji bằng node:test (có sẵn trong Node 22), không cần cài thêm thư viện.
// Mỗi lần chạy dùng một file CSDL tạm nên không đụng vào kumoji.db thật.
const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const os = require('node:os');
const path = require('node:path');
const fs = require('node:fs');

const PORT = 3911;
const BASE = `http://127.0.0.1:${PORT}`;
const dbFile = path.join(os.tmpdir(), `kumoji_test_${Date.now()}.db`);
let server;

async function goi(method, url, { body, token } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(BASE + url, {
    method,
    headers,
    body: body === undefined ? undefined : typeof body === 'string' ? body : JSON.stringify(body),
  });
  const text = await res.text();
  return { status: res.status, data: text ? JSON.parse(text) : null };
}

const dangKy = async (email, password = '123456', fullName = 'An') =>
  (await goi('POST', '/auth/register', { body: { email, password, fullName } }));

before(async () => {
  let loiServer = '';
  let daThoat = false;
  server = spawn(process.execPath, [path.join(__dirname, '..', 'src', 'server.js')], {
    env: { ...process.env, PORT: String(PORT), DB_FILE: dbFile },
    stdio: ['ignore', 'ignore', 'pipe'],
  });
  server.stderr.on('data', (d) => { loiServer += d.toString(); });
  server.on('exit', () => { daThoat = true; });
  // Chờ tối đa 30 giây (lần chạy đầu trên Windows có thể chậm do quét virus node_modules).
  for (let i = 0; i < 300; i++) {
    if (daThoat) throw new Error('Server dừng ngay khi khởi động. Lỗi của server:\n' + loiServer);
    try { if ((await fetch(BASE + '/health')).ok) return; } catch (_) {}
    await new Promise((r) => setTimeout(r, 100));
  }
  throw new Error('Server không phản hồi sau 30 giây tại ' + BASE + '/health. Lỗi của server:\n' + loiServer);
});

after(async () => {
  if (server && server.exitCode === null) {
    const thoat = new Promise((r) => server.once('exit', r));
    server.kill();
    await thoat;
  }
  // Windows có thể còn giữ file thêm một lúc: thử lại vài lần, thất bại cũng không làm hỏng kết quả test.
  for (const hau of ['', '-wal', '-shm']) {
    for (let i = 0; i < 5; i++) {
      try { fs.rmSync(dbFile + hau, { force: true }); break; } catch (_) { await new Promise((r) => setTimeout(r, 200)); }
    }
  }
});

// ---------- Xác thực ----------
test('TC01 đăng ký thành công, trả JWT và thông tin người dùng', async () => {
  const r = await dangKy('a@gmail.com');
  assert.equal(r.status, 201);
  assert.ok(r.data.token.split('.').length === 3);
  assert.deepEqual(r.data.user, { email: 'a@gmail.com', fullName: 'An' });
});

test('TC02 đăng ký trùng email (không phân biệt hoa thường) bị từ chối', async () => {
  const r = await dangKy(' A@Gmail.com ', 'abcdef');
  assert.equal(r.status, 409);
  assert.equal(r.data.error, 'Email này đã được đăng ký');
});

test('TC03 đăng ký sai định dạng email / mật khẩu ngắn', async () => {
  assert.equal((await dangKy('khong-phai-email')).status, 400);
  const r = await dangKy('b@gmail.com', '123');
  assert.equal(r.status, 400);
  assert.equal(r.data.error, 'Mật khẩu tối thiểu 6 ký tự');
});

test('TC04 đăng nhập đúng mật khẩu', async () => {
  const r = await goi('POST', '/auth/login', { body: { email: 'a@gmail.com', password: '123456' } });
  assert.equal(r.status, 200);
  assert.ok(r.data.token);
});

test('TC05 sai mật khẩu và email chưa đăng ký trả cùng một thông báo', async () => {
  const sai = await goi('POST', '/auth/login', { body: { email: 'a@gmail.com', password: 'sai-roi' } });
  const khong = await goi('POST', '/auth/login', { body: { email: 'khong@co.com', password: '123456' } });
  assert.equal(sai.status, 401);
  assert.equal(khong.status, 401);
  assert.equal(sai.data.error, khong.data.error);
});

test('TC06 /auth/me: có token đúng thì 200, thiếu hoặc sai token thì 401', async () => {
  const { data } = await goi('POST', '/auth/login', { body: { email: 'a@gmail.com', password: '123456' } });
  assert.equal((await goi('GET', '/auth/me', { token: data.token })).status, 200);
  assert.equal((await goi('GET', '/auth/me')).status, 401);
  assert.equal((await goi('GET', '/auth/me', { token: 'token.gia.mao' })).status, 401);
});

test('TC07 mật khẩu lưu dưới dạng băm bcrypt, không lưu chữ thường', async () => {
  const { DatabaseSync } = require('node:sqlite');
  const db = new DatabaseSync(dbFile, { readOnly: true });
  const row = db.prepare('SELECT password_hash FROM users WHERE email = ?').get('a@gmail.com');
  db.close();
  assert.notEqual(row.password_hash, '123456');
  assert.match(row.password_hash, /^\$2[aby]\$10\$/);
});

// ---------- Từ vựng cá nhân (CRUD + phân quyền) ----------
async function tokenCua(email) {
  const r = await goi('POST', '/auth/login', { body: { email, password: '123456' } });
  return r.status === 200 ? r.data.token : (await dangKy(email)).data.token;
}

test('TC08 thêm từ hợp lệ rồi đọc lại', async () => {
  const token = await tokenCua('a@gmail.com');
  const them = await goi('POST', '/personal-words', { token, body: { kanji: '猫', kana: 'ねこ', romaji: 'neko', meaning: 'Con mèo' } });
  assert.equal(them.status, 201);
  const ds = await goi('GET', '/personal-words', { token });
  assert.equal(ds.status, 200);
  assert.equal(ds.data.length, 1);
  assert.equal(ds.data[0].kana, 'ねこ');
});

test('TC09 thiếu kana hoặc nghĩa, hoặc quá dài, bị từ chối', async () => {
  const token = await tokenCua('a@gmail.com');
  assert.equal((await goi('POST', '/personal-words', { token, body: { kana: '', meaning: 'x' } })).status, 400);
  assert.equal((await goi('POST', '/personal-words', { token, body: { kana: 'いぬ', meaning: '  ' } })).status, 400);
  assert.equal((await goi('POST', '/personal-words', { token, body: { kana: 'あ'.repeat(41), meaning: 'x' } })).status, 400);
});

test('TC10 thêm từ trùng kana bị từ chối (409)', async () => {
  const token = await tokenCua('a@gmail.com');
  const r = await goi('POST', '/personal-words', { token, body: { kana: 'ねこ', meaning: 'Mèo' } });
  assert.equal(r.status, 409);
  assert.equal(r.data.error, 'Từ này đã có trong danh sách');
});

test('TC11 sửa từ của mình', async () => {
  const token = await tokenCua('a@gmail.com');
  const id = (await goi('GET', '/personal-words', { token })).data[0].id;
  const r = await goi('PUT', `/personal-words/${id}`, { token, body: { kana: 'ねこ', meaning: 'Mèo nhà' } });
  assert.equal(r.status, 200);
  assert.equal(r.data.meaning, 'Mèo nhà');
});

test('TC12 sửa/xóa từ không tồn tại hoặc mã không hợp lệ', async () => {
  const token = await tokenCua('a@gmail.com');
  assert.equal((await goi('PUT', '/personal-words/99999', { token, body: { kana: 'いぬ', meaning: 'Chó' } })).status, 404);
  assert.equal((await goi('DELETE', '/personal-words/99999', { token })).status, 404);
  assert.equal((await goi('DELETE', '/personal-words/abc', { token })).status, 400);
});

test('TC13 người B không thấy, không sửa, không xóa được từ của người A', async () => {
  const tokenA = await tokenCua('a@gmail.com');
  const tokenB = await tokenCua('b@gmail.com');
  const idA = (await goi('GET', '/personal-words', { token: tokenA })).data[0].id;
  assert.deepEqual((await goi('GET', '/personal-words', { token: tokenB })).data, []);
  assert.equal((await goi('PUT', `/personal-words/${idA}`, { token: tokenB, body: { kana: 'ねこ', meaning: 'Hack' } })).status, 404);
  assert.equal((await goi('DELETE', `/personal-words/${idA}`, { token: tokenB })).status, 404);
  // Từ của A vẫn nguyên vẹn
  assert.equal((await goi('GET', '/personal-words', { token: tokenA })).data[0].meaning, 'Mèo nhà');
});

test('TC14 không có token thì mọi route dữ liệu trả 401', async () => {
  assert.equal((await goi('GET', '/personal-words')).status, 401);
  assert.equal((await goi('POST', '/personal-words', { body: { kana: 'あ', meaning: 'x' } })).status, 401);
  assert.equal((await goi('GET', '/quiz-results')).status, 401);
  assert.equal((await goi('POST', '/quiz-results', { body: { quizSet: 'N5', score: 1, total: 2 } })).status, 401);
});

test('TC15 xóa từ của mình trả 204 rồi danh sách rỗng', async () => {
  const token = await tokenCua('a@gmail.com');
  const id = (await goi('GET', '/personal-words', { token })).data[0].id;
  assert.equal((await goi('DELETE', `/personal-words/${id}`, { token })).status, 204);
  assert.deepEqual((await goi('GET', '/personal-words', { token })).data, []);
});

// ---------- Kết quả quiz ----------
test('TC16 lưu kết quả quiz hợp lệ và đọc lại, mới nhất trước', async () => {
  const token = await tokenCua('a@gmail.com');
  const r1 = await goi('POST', '/quiz-results', { token, body: { quizSet: 'Từ vựng', score: 6, total: 10, takenAt: '2026-11-01T00:00:00Z' } });
  const r2 = await goi('POST', '/quiz-results', { token, body: { quizSet: 'Từ vựng', score: 9, total: 10, takenAt: '2026-11-02T00:00:00Z' } });
  assert.equal(r1.status, 201);
  assert.equal(r2.status, 201);
  const ds = (await goi('GET', '/quiz-results', { token })).data;
  assert.equal(ds.length, 2);
  assert.equal(ds[0].score, 9);
});

test('TC17 điểm không hợp lệ bị từ chối (âm, lớn hơn tổng, tổng 0, không phải số nguyên)', async () => {
  const token = await tokenCua('a@gmail.com');
  for (const body of [
    { quizSet: 'N5', score: -1, total: 10 },
    { quizSet: 'N5', score: 11, total: 10 },
    { quizSet: 'N5', score: 0, total: 0 },
    { quizSet: 'N5', score: 5.5, total: 10 },
    { quizSet: '', score: 1, total: 10 },
  ]) {
    assert.equal((await goi('POST', '/quiz-results', { token, body })).status, 400, JSON.stringify(body));
  }
});

test('TC18 lịch sử quiz tách riêng theo người dùng', async () => {
  const tokenB = await tokenCua('b@gmail.com');
  assert.deepEqual((await goi('GET', '/quiz-results', { token: tokenB })).data, []);
});

// ---------- Ngoại lệ chung ----------
test('TC19 JSON sai cú pháp trả 400 dạng JSON; đường dẫn lạ trả 404 dạng JSON', async () => {
  const r = await goi('POST', '/auth/login', { body: '{khong phai json' });
  assert.equal(r.status, 400);
  assert.equal(r.data.error, 'JSON không hợp lệ');
  assert.equal((await goi('GET', '/khong-co')).status, 404);
});

test('TC20 xóa người dùng thì dữ liệu liên quan bị xóa theo (ON DELETE CASCADE)', async () => {
  const { DatabaseSync } = require('node:sqlite');
  const db = new DatabaseSync(dbFile);
  db.exec('PRAGMA foreign_keys = ON');
  const u = db.prepare('SELECT id FROM users WHERE email = ?').get('a@gmail.com');
  const truoc = db.prepare('SELECT COUNT(*) AS n FROM quiz_results WHERE user_id = ?').get(u.id).n;
  db.prepare('DELETE FROM users WHERE id = ?').run(u.id);
  const sau = db.prepare('SELECT COUNT(*) AS n FROM quiz_results WHERE user_id = ?').get(u.id).n;
  db.close();
  assert.ok(truoc > 0);
  assert.equal(sau, 0);
});
