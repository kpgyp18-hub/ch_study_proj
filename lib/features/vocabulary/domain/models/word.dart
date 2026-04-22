class Word {
  final String id;
  final String hanzi;
  final String pinyin;
  final String meaning;
  final String level;

  const Word({
    required this.id,
    required this.hanzi,
    required this.pinyin,
    required this.meaning,
    required this.level,
  });

  factory Word.fromJson(Map<String, dynamic> json) => Word(
        id: json['id'] as String,
        hanzi: json['hanzi'] as String,
        pinyin: json['pinyin'] as String,
        meaning: json['meaning'] as String,
        level: json['level'] as String,
      );
}
