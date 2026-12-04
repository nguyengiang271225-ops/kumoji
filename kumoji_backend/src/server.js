const express = require('express');
const cors = require('cors');

require('./db'); // mở CSDL và tạo bảng khi khởi động

const app = express();
app.use(cors()); // cho phép app Flutter chạy trên Chrome (khác cổng) gọi API
app.use(express.json());

app.get('/health', (_req, res) => res.json({ status: 'ok' }));
app.use('/auth', require('./routes/auth'));
app.use('/personal-words', require('./routes/personalWords'));
app.use('/quiz-results', require('./routes/quizResults'));

app.use((_req, res) => res.status(404).json({ error: 'Không tìm thấy đường dẫn' }));

// Bắt mọi lỗi còn lại (kể cả JSON gửi lên bị sai cú pháp) để luôn trả JSON thay vì trang HTML.
app.use((err, _req, res, _next) => {
  if (err.type === 'entity.parse.failed') return res.status(400).json({ error: 'JSON không hợp lệ' });
  console.error(err);
  res.status(500).json({ error: 'Lỗi máy chủ' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Kumoji API đang chạy tại http://localhost:${PORT}`));
