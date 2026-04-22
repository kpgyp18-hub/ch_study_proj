import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models/word.dart';

class VocabularyRepository {
  List<Word>? _cache;

  Future<List<Word>> loadHsk1() async {
    _cache ??= await _load('assets/data/hsk1_words.json');
    return _cache!;
  }

  Future<List<Word>> _load(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Word.fromJson(e as Map<String, dynamic>)).toList();
  }
}
