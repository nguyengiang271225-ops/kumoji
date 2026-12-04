import 'package:flutter/material.dart';

import '../main.dart';
import '../models/tu_ca_nhan.dart';
import '../services/dich_vu_tai_khoan.dart';
import '../services/kho_tu_ca_nhan.dart';
import '../services/phat_am.dart';

/// Màn "Từ của tôi": người dùng tự thêm, xem, sửa, xóa và tìm từ vựng.
class TuCaNhanScreen extends StatefulWidget {
  const TuCaNhanScreen({super.key});

  @override
  State<TuCaNhanScreen> createState() => _TuCaNhanScreenState();
}

class _TuCaNhanScreenState extends State<TuCaNhanScreen> {
  final _oTim = TextEditingController();
  String _email = 'khach';
  List<TuCaNhan> _ds = [];
  bool _dangTai = true;
  String? _loi;

  @override
  void initState() {
    super.initState();
    _taiDuLieu();
  }

  @override
  void dispose() {
    _oTim.dispose();
    PhatAm.dung();
    super.dispose();
  }

  Future<void> _taiDuLieu() async {
    setState(() {
      _dangTai = true;
      _loi = null;
    });
    try {
      final tk = await AuthService.layTaiKhoanHienTai();
      _email = tk?.email ?? 'khach';
      final ds = await KhoTuCaNhan.layDanhSach(_email);
      if (!mounted) return;
      setState(() {
        _ds = ds;
        _dangTai = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loi = 'Không tải được dữ liệu. Vui lòng thử lại.';
        _dangTai = false;
      });
    }
  }

  Future<void> _moHopThoai([TuCaNhan? tu]) async {
    final kanji = TextEditingController(text: tu?.kanji ?? '');
    final kana = TextEditingController(text: tu?.kana ?? '');
    final romaji = TextEditingController(text: tu?.romaji ?? '');
    final nghia = TextEditingController(text: tu?.nghia ?? '');
    final khoaForm = GlobalKey<FormState>();
    String? loiLuu;

    final daLuu = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setHop) => AlertDialog(
          title: Text(tu == null ? 'Thêm từ mới' : 'Sửa từ'),
          content: SingleChildScrollView(
            child: Form(
              key: khoaForm,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: kanji,
                    decoration: const InputDecoration(labelText: 'Kanji (không bắt buộc)'),
                  ),
                  TextFormField(
                    controller: kana,
                    decoration: const InputDecoration(labelText: 'Cách đọc (kana) *'),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Vui lòng nhập cách đọc' : null,
                  ),
                  TextFormField(
                    controller: romaji,
                    decoration: const InputDecoration(labelText: 'Romaji (không bắt buộc)'),
                  ),
                  TextFormField(
                    controller: nghia,
                    decoration: const InputDecoration(labelText: 'Nghĩa *'),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Vui lòng nhập nghĩa' : null,
                  ),
                  if (loiLuu != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(loiLuu!, style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () async {
                if (!khoaForm.currentState!.validate()) return;
                final String? loi;
                if (tu == null) {
                  loi = await KhoTuCaNhan.them(
                    _email,
                    kanji: kanji.text,
                    kana: kana.text,
                    romaji: romaji.text,
                    nghia: nghia.text,
                  );
                } else {
                  loi = await KhoTuCaNhan.sua(
                    _email,
                    tu.id,
                    kanji: kanji.text,
                    kana: kana.text,
                    romaji: romaji.text,
                    nghia: nghia.text,
                  );
                }
                if (loi != null) {
                  setHop(() => loiLuu = loi);
                  return;
                }
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    kanji.dispose();
    kana.dispose();
    romaji.dispose();
    nghia.dispose();

    if (daLuu == true) {
      await _taiDuLieu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tu == null ? 'Đã thêm từ mới' : 'Đã cập nhật từ'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _xoa(TuCaNhan tu) async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa từ?'),
        content: Text('Bạn có chắc muốn xóa "${tu.hienThi}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (dongY != true) return;
    await KhoTuCaNhan.xoa(_email, tu.id);
    await _taiDuLieu();
  }

  Widget _noiDung() {
    if (_dangTai) return const Center(child: CircularProgressIndicator());
    if (_loi != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loi!),
            const SizedBox(height: 8),
            FilledButton(onPressed: _taiDuLieu, child: const Text('Thử lại')),
          ],
        ),
      );
    }
    final hienThi = KhoTuCaNhan.loc(_ds, _oTim.text);
    if (_ds.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Chưa có từ nào.\nBấm nút + để thêm từ đầu tiên của bạn!',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (hienThi.isEmpty) {
      return const Center(child: Text('Không tìm thấy từ phù hợp'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: hienThi.length,
      itemBuilder: (_, i) {
        final t = hienThi[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
              t.hienThi,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: kXanhDam,
              ),
            ),
            subtitle: Text(
              '${t.kanji.isNotEmpty ? '${t.kana}  •  ' : ''}'
                  '${t.romaji.isNotEmpty ? '${t.romaji}\n' : ''}'
                  '${t.nghia}',
            ),
            isThreeLine: t.romaji.isNotEmpty,
            onTap: () => _moHopThoai(t),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Nghe phát âm',
                  icon: const Icon(Icons.volume_up, color: kXanhBien),
                  onPressed: () => PhatAm.doc(t.kana),
                ),
                IconButton(
                  tooltip: 'Xóa',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _xoa(t),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNenTrang,
      appBar: AppBar(
        backgroundColor: kXanhBien,
        foregroundColor: Colors.white,
        title: const Text('Từ của tôi'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kXanhBien,
        foregroundColor: Colors.white,
        tooltip: 'Thêm từ',
        onPressed: () => _moHopThoai(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _oTim,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tìm theo chữ Nhật, romaji hoặc nghĩa...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _noiDung()),
        ],
      ),
    );
  }
}
