class TuVung {
  final String kanji;
  final String hiragana;
  final String romaji;
  final String nghia;

  TuVung({
    required this.kanji,
    required this.hiragana,
    required this.romaji,
    required this.nghia,
  });
}

List<TuVung> danhSachTuVungMau = [
  TuVung(kanji: '学校', hiragana: 'がっこう', romaji: 'gakkou', nghia: 'Trường học'),
  TuVung(kanji: '先生', hiragana: 'せんせい', romaji: 'sensei', nghia: 'Giáo viên'),
  TuVung(kanji: '学生', hiragana: 'がくせい', romaji: 'gakusei', nghia: 'Học sinh, sinh viên'),
  TuVung(kanji: '友達', hiragana: 'ともだち', romaji: 'tomodachi', nghia: 'Bạn bè'),
  TuVung(kanji: '本', hiragana: 'ほん', romaji: 'hon', nghia: 'Sách'),
  TuVung(kanji: '水', hiragana: 'みず', romaji: 'mizu', nghia: 'Nước'),
  TuVung(kanji: '食べる', hiragana: 'たべる', romaji: 'taberu', nghia: 'Ăn'),
  TuVung(kanji: '飲む', hiragana: 'のむ', romaji: 'nomu', nghia: 'Uống'),
];