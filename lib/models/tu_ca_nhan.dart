/// Từ vựng do người dùng tự thêm (khác với danh sách từ có sẵn trong app).
class TuCaNhan {
  final String id;
  final String kanji;
  final String kana;
  final String romaji;
  final String nghia;

  const TuCaNhan({
    required this.id,
    this.kanji = '',
    required this.kana,
    this.romaji = '',
    required this.nghia,
  });

  /// Chữ hiển thị chính: ưu tiên kanji, không có thì dùng kana.
  String get hienThi => kanji.isNotEmpty ? kanji : kana;

  TuCaNhan copyWith({String? kanji, String? kana, String? romaji, String? nghia}) {
    return TuCaNhan(
      id: id,
      kanji: kanji ?? this.kanji,
      kana: kana ?? this.kana,
      romaji: romaji ?? this.romaji,
      nghia: nghia ?? this.nghia,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'kanji': kanji,
    'kana': kana,
    'romaji': romaji,
    'nghia': nghia,
  };

  factory TuCaNhan.fromMap(Map<String, dynamic> map) => TuCaNhan(
    id: map['id'] as String,
    kanji: (map['kanji'] as String?) ?? '',
    kana: map['kana'] as String,
    romaji: (map['romaji'] as String?) ?? '',
    nghia: map['nghia'] as String,
  );
}
