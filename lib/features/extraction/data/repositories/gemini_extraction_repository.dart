import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/poem_entity.dart';
import '../../domain/repositories/extraction_repository.dart';
import '../../../../core/constants/api_keys.dart';

class GeminiExtractionRepository implements ExtractionRepository {
  final String? _defaultApiKey;

  GeminiExtractionRepository({
    String? defaultApiKey,
  }) : _defaultApiKey = defaultApiKey ?? ApiKeys.geminiApiKey;

  @override
  Future<Either<Failure, PoemEntity>> extractPoetryFromImage(File imageFile,
      {String? apiKey}) async {
    final key = apiKey ?? _defaultApiKey;
    if (key == null || key.isEmpty) {
      return const Left(ServerFailure('API Key is missing for Gemini.'));
    }

    try {
      // Call Gemini directly (no storage upload needed)
      final model = GenerativeModel(
        model: 'gemini-3-flash-preview',
        apiKey: key,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
        ),
      );

      final imageBytes = await imageFile.readAsBytes();
      final prompt = Content.multi([
        TextPart('''
          أنت خبير في الشعر العربي. قم بتحليل هذه الصورة واستخراج الأبيات الشعرية منها.

          المطلوب:
          1. استخرج كل بيت شعري على حدة
          2. لكل بيت، حدد الصدر (الشطر الأول) والعجز (الشطر الثاني)
          3. إذا كان هناك عنوان للقصيدة، استخرجه
          4. إذا كان هناك اسم الشاعر، استخرجه

          ملاحظات مهمة:
          - تأكد من دقة النص العربي والحفاظ على التشكيل إن وجد
          - افصل بين الصدر والعجز بدقة
          - إذا لم تجد شعراً في الصورة، أرجع قائمة فارغة

          الصيغة المطلوبة (JSON فقط):
          {
            "verses": [
              { "sadr": "نص الصدر", "ajuz": "نص العجز" }
            ],
            "title": "عنوان القصيدة (اختياري)",
            "poet": "اسم الشاعر (اختياري)"
          }
          '''),
        DataPart('image/jpeg', imageBytes),
      ]);

      final response = await _generateWithRetry(model, prompt);
      final responseText = response?.text;

      // Log the AI response for debugging
      debugPrint('=== GEMINI AI RESPONSE ===');
      debugPrint(responseText ?? 'null');
      debugPrint('========================');

      if (responseText == null) {
        return const Left(ServerFailure('Gemini returned no response.'));
      }

      // Parse JSON
      final jsonMap = jsonDecode(responseText) as Map<String, dynamic>;
      final versesList = (jsonMap['verses'] as List<dynamic>?)
              ?.map((v) => Verse.fromJson(v as Map<String, dynamic>))
              .toList() ??
          [];

      if (versesList.isEmpty) {
        return Right(PoemEntity(
            verses: [],
            title: jsonMap['title'] as String?,
            poet: jsonMap['poet'] as String?));
      }

      return Right(PoemEntity(
        verses: versesList,
        title: jsonMap['title'] as String?,
        poet: jsonMap['poet'] as String?,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<GenerateContentResponse?> _generateWithRetry(
      GenerativeModel model, Content prompt) async {
    int attempts = 0;
    const maxRetries = 3;

    while (attempts < maxRetries) {
      try {
        return await model.generateContent([prompt]);
      } catch (e) {
        attempts++;
        final errorStr = e.toString().toLowerCase();

        // Retry if service is overloaded or busy (503)
        if (errorStr.contains('503') ||
            errorStr.contains('overloaded') ||
            errorStr.contains('busy')) {
          if (attempts >= maxRetries) rethrow;

          final delayInSeconds =
              pow(2, attempts - 1).toInt(); // 1, 2, 4 seconds
          debugPrint(
              'Gemini busy (503). Retrying in ${delayInSeconds}s... (Attempt $attempts/$maxRetries)');
          await Future.delayed(Duration(seconds: delayInSeconds));
        } else {
          rethrow; // Non-retryable error
        }
      }
    }
    return null;
  }
}
