import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Lỗi khi gọi API. [message] là câu tiếng Việt để hiển thị cho người dùng.
class ApiException implements Exception {
  final String message;
  final int? statusCode; // null nghĩa là không kết nối được máy chủ

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Tầng gọi RESTful API: gắn JWT vào header và đổi lỗi mạng/HTTP thành [ApiException].
class ApiClient {
  /// Chrome và máy thật dùng localhost. Máy ảo Android thấy máy tính qua 10.0.2.2.
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static const _kho = FlutterSecureStorage();
  static const _khoaToken = 'kumoji_jwt';
  static const _khoaNguoiDung = 'kumoji_nguoi_dung';
  static const _hetGio = Duration(seconds: 10);

  static Future<String?> layToken() => _kho.read(key: _khoaToken);

  static Future<void> luuPhien(String token, String nguoiDungJson) async {
    await _kho.write(key: _khoaToken, value: token);
    await _kho.write(key: _khoaNguoiDung, value: nguoiDungJson);
  }

  /// Thông tin người dùng lần đăng nhập gần nhất, dùng khi tạm mất mạng.
  static Future<String?> layNguoiDungDaLuu() => _kho.read(key: _khoaNguoiDung);

  static Future<void> xoaPhien() async {
    await _kho.delete(key: _khoaToken);
    await _kho.delete(key: _khoaNguoiDung);
  }

  /// Gọi API và trả về JSON đã giải mã (null nếu máy chủ trả 204).
  static Future<dynamic> goi(
    String phuongThuc,
    String duongDan, {
    Map<String, dynamic>? body,
    bool canToken = true,
  }) async {
    final header = <String, String>{'Content-Type': 'application/json'};
    if (canToken) {
      final token = await layToken();
      if (token != null) header['Authorization'] = 'Bearer $token';
    }

    final uri = Uri.parse('$baseUrl$duongDan');
    final noiDung = body == null ? null : jsonEncode(body);

    final http.Response res;
    try {
      final Future<http.Response> yeuCau;
      switch (phuongThuc) {
        case 'GET':
          yeuCau = http.get(uri, headers: header);
        case 'POST':
          yeuCau = http.post(uri, headers: header, body: noiDung);
        case 'PUT':
          yeuCau = http.put(uri, headers: header, body: noiDung);
        case 'DELETE':
          yeuCau = http.delete(uri, headers: header);
        default:
          throw ArgumentError('Phương thức không hỗ trợ: $phuongThuc');
      }
      res = await yeuCau.timeout(_hetGio);
    } on ArgumentError {
      rethrow;
    } catch (_) {
      throw const ApiException('Không kết nối được máy chủ. Hãy kiểm tra mạng rồi thử lại.');
    }

    dynamic duLieu;
    if (res.body.isNotEmpty) {
      try {
        duLieu = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        duLieu = null;
      }
    }

    if (res.statusCode >= 400) {
      // Token hết hạn hoặc sai: xóa phiên để app quay về trạng thái chưa đăng nhập.
      if (res.statusCode == 401 && canToken) await xoaPhien();
      final loi = duLieu is Map ? duLieu['error'] as String? : null;
      throw ApiException(loi ?? 'Có lỗi xảy ra (mã ${res.statusCode})', res.statusCode);
    }
    return duLieu;
  }
}
