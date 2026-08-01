import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'controllers/image_controller.dart';
import 'controllers/ocr_controller.dart';
import 'controllers/theme_controller.dart';
import 'services/ocr_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final OcrService ocrService = TesseractOcrService();
  try {
    await ocrService.initialize();
  } catch (e) {
    // El servicio se inicializa de forma perezosa la primera vez que
    // se usa extractText.
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(),
        ),
        ChangeNotifierProvider<OcrController>(
          create: (_) => OcrController(ocrService),
        ),
        ChangeNotifierProvider<ImageController>(
          create: (_) => ImageController(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
