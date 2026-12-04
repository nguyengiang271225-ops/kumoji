import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Giả lập flutter_secure_storage bằng một Map trong bộ nhớ.
/// Gọi trong setUp() của mọi test có dùng token (ApiClient, AuthService...).
void giaLapSecureStorage([Map<String, String>? banDau]) {
  final kho = <String, String>{...?banDau};
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (MethodCall call) async {
      final args = call.arguments;
      final key = args is Map ? args['key'] as String? : null;
      switch (call.method) {
        case 'read':
          return kho[key];
        case 'write':
          kho[key!] = args['value'] as String;
          return null;
        case 'delete':
          kho.remove(key);
          return null;
        case 'containsKey':
          return kho.containsKey(key);
        case 'readAll':
          return Map<String, String>.from(kho);
        case 'deleteAll':
          kho.clear();
          return null;
      }
      return null;
    },
  );
}
