/// Representa el resultado de una operacion de reconocimiento optico de caracteres.
class OcrResult {
  final String text;
  final double confidence;
  final String language;
  final DateTime timestamp;

  OcrResult({
    required this.text,
    required this.confidence,
    required this.language,
    required this.timestamp,
  });

  OcrResult copyWith({
    String? text,
    double? confidence,
    String? language,
    DateTime? timestamp,
  }) {
    return OcrResult(
      text: text ?? this.text,
      confidence: confidence ?? this.confidence,
      language: language ?? this.language,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
