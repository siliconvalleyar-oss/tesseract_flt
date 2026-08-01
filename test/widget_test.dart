import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tesseract_flt/models/ocr_result.dart';
import 'package:tesseract_flt/views/main_menu_view.dart';

void main() {
  testWidgets('OcrResult.copyWith actualiza el texto', (tester) async {
    final OcrResult result = OcrResult(
      text: 'Hola Mundo',
      confidence: 0.95,
      language: 'spa+eng',
      timestamp: DateTime(2024, 1, 1),
    );

    final OcrResult copied = result.copyWith(text: 'Nuevo Texto');
    expect(copied.text, 'Nuevo Texto');
    expect(copied.confidence, 0.95);
  });

  testWidgets('MainMenuView muestra titulo y botones', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainMenuView()));

    expect(find.text('OCR App'), findsOneWidget);
    expect(find.text('Camara'), findsOneWidget);
    expect(find.text('Galeria'), findsOneWidget);
  });
}
