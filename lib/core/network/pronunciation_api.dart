import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config/app_config.dart';

class PronunciationResult {
  final double acousticScore;
  final double textScore;
  final double combinedScore;
  final String feedback;
  final String recognizedText;
  final String expectedText;

  const PronunciationResult({
    required this.acousticScore,
    required this.textScore,
    required this.combinedScore,
    required this.feedback,
    required this.recognizedText,
    required this.expectedText,
  });

  factory PronunciationResult.fromJson(Map<String, dynamic> json) =>
      PronunciationResult(
        acousticScore: (json['acoustic_score'] as num).toDouble(),
        textScore: (json['text_score'] as num).toDouble(),
        combinedScore: (json['combined_score'] as num).toDouble(),
        feedback: json['feedback'] as String,
        recognizedText: json['recognized_text'] as String,
        expectedText: json['expected_text'] as String,
      );
}

class PronunciationApi {
  final AppConfig config;

  const PronunciationApi(this.config);

  String get _mlBaseUrl => config.mlBaseUrl;

  Future<PronunciationResult> analyze({
    required Uint8List audioBytes,
    required String audioMimeType,
    required String hanzi,
    required String recognizedText,
  }) async {
    final uri = Uri.parse('$_mlBaseUrl/api/v1/pronunciation/analyze');
    final request = http.MultipartRequest('POST', uri)
      ..fields['hanzi'] = hanzi
      ..fields['recognized_text'] = recognizedText
      ..files.add(http.MultipartFile.fromBytes(
        'audio',
        audioBytes,
        filename: 'recording.webm',
      ));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      throw Exception('Pronunciation analysis failed: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return PronunciationResult.fromJson(decoded);
  }
}
