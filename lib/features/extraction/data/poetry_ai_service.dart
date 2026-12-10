import 'dart:convert';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_limits.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/entities/poem_entity.dart';
import 'poetry_prompts.dart';
import 'tolerant_app_check.dart';

/// Extracts Arabic poetry from images, videos, frames and captions using
/// Gemini through Firebase AI Logic (no API key ships in the app; requests
/// are protected by App Check).
class PoetryAiService {
  PoetryAiService({FirebaseStorage? storage}) : _storage = storage;

  final FirebaseStorage? _storage;

  /// Candidate models, cheapest first. The first one that responds is
  /// reused, so a retired or unavailable model doesn't break extraction.
  /// Flash-Lite reads screenshots, frames and captions well at a fraction of
  /// Flash's price; Flash stays as the fallback.
  static const _models = ['gemini-3-flash-lite', 'gemini-2.5-flash-lite', 'gemini-3-flash', 'gemini-2.5-flash'];
  int _modelIndex = 0;

  /// Video (Pro only) needs Arabic speech recognition of recited classical
  /// poetry, where the full Flash model is noticeably more accurate.
  static const _videoModels = ['gemini-3-flash', 'gemini-2.5-flash'];
  int _videoModelIndex = 0;

  static final _appCheck = TolerantAppCheck(FirebaseAppCheck.instance);

  static final _schema = Schema.object(
    properties: {
      'verses': Schema.array(
        items: Schema.object(properties: {
          'sadr': Schema.string(description: 'الشطر الأول'),
          'ajuz': Schema.string(description: 'الشطر الثاني (قد يكون فارغاً)'),
        }),
      ),
      'title': Schema.string(description: 'عنوان القصيدة إن وجد', nullable: true),
      'poet': Schema.string(description: 'اسم الشاعر إن وجد', nullable: true),
      'uncertain': Schema.array(
        items: Schema.string(),
        description: 'كلمات غير واضحة في المصدر لم تتأكد من قراءتها، كما كتبتها في الأبيات',
        nullable: true,
      ),
    },
    optionalProperties: ['title', 'poet', 'uncertain'],
  );

  GenerativeModel _model(FirebaseAI ai, String name) => ai.generativeModel(
        model: name,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: _schema,
          temperature: 0.2,
        ),
      );

  Future<PoemEntity> _generate(
    List<Part> parts, {
    required PoemSource source,
    FirebaseAI? backend,
  }) async {
    final ai = backend ?? (FirebaseAI.googleAI()..appCheck = _appCheck);
    final video = source == PoemSource.video;
    final models = video ? _videoModels : _models;
    Object? lastError;
    for (var i = video ? _videoModelIndex : _modelIndex; i < models.length; i++) {
      try {
        final response = await _withRetry(
          () => _model(ai, models[i]).generateContent([Content.multi(parts)]),
        );
        if (video) {
          _videoModelIndex = i;
        } else {
          _modelIndex = i;
        }
        final text = response.text;
        if (text == null || text.trim().isEmpty) {
          return PoemEntity(verses: const [], source: source);
        }
        final json = jsonDecode(text) as Map<String, dynamic>;
        return PoemEntity.fromJson(json, source: source);
      } on FirebaseAIException catch (e) {
        lastError = e;
        final msg = e.message.toLowerCase();
        final modelMissing = msg.contains('not found') ||
            msg.contains('not_found') ||
            msg.contains('404') ||
            msg.contains('is not supported');
        if (!modelMissing) rethrow;
        debugPrint('Model ${models[i]} unavailable, trying next.');
      }
    }
    throw lastError ?? const AppException('تعذّر استخراج الأبيات حالياً.');
  }

  Future<T> _withRetry<T>(Future<T> Function() run) async {
    const attempts = 3;
    for (var attempt = 1;; attempt++) {
      try {
        return await run();
      } on FirebaseAIException catch (e) {
        final msg = e.message.toLowerCase();
        final transient =
            msg.contains('503') || msg.contains('overloaded') || msg.contains('unavailable');
        if (!transient || attempt >= attempts) rethrow;
        await Future.delayed(Duration(seconds: 1 << (attempt - 1)));
      }
    }
  }

  Future<PoemEntity> fromImage(Uint8List bytes, {String mimeType = 'image/jpeg'}) {
    return _generate(
      [TextPart(PoetryPrompts.image), InlineDataPart(mimeType, bytes)],
      source: PoemSource.image,
    );
  }

  Future<PoemEntity> fromFrames(List<Uint8List> frames) {
    if (frames.isEmpty) throw const AppException('اختر لقطة واحدة على الأقل.');
    return _generate(
      [
        TextPart(PoetryPrompts.frames),
        for (final f in frames) InlineDataPart('image/jpeg', f),
      ],
      source: PoemSource.frames,
    );
  }

  Future<PoemEntity> fromCaption({
    required String caption,
    String? author,
    Uint8List? thumbnail,
  }) {
    return _generate(
      [
        TextPart(PoetryPrompts.link(caption: caption, author: author)),
        if (thumbnail != null) InlineDataPart('image/jpeg', thumbnail),
      ],
      source: PoemSource.link,
    );
  }

  /// Small videos are sent inline. Larger ones are uploaded to Cloud Storage
  /// (deleted right after) and read through the Vertex AI backend.
  Future<PoemEntity> fromVideo(File file, {required String uid}) async {
    final size = await file.length();
    if (size > AppLimits.maxVideoBytes) {
      throw const AppException('حجم المقطع كبير جداً. اختر مقطعاً أقصر.');
    }
    final mime = videoMimeType(file.path);
    if (size <= AppLimits.inlineVideoMaxBytes) {
      final bytes = await file.readAsBytes();
      return _generate(
        [TextPart(PoetryPrompts.video), InlineDataPart(mime, bytes)],
        source: PoemSource.video,
      );
    }

    final storage = _storage ?? FirebaseStorage.instance;
    final ext = file.path.split('.').last.toLowerCase();
    final ref = storage.ref('users/$uid/uploads/${const Uuid().v4()}.$ext');
    try {
      await ref.putFile(file, SettableMetadata(contentType: mime));
      final uri = 'gs://${ref.bucket}/${ref.fullPath}';
      return await _generate(
        [TextPart(PoetryPrompts.video), FileData(mime, uri)],
        source: PoemSource.video,
        backend: FirebaseAI.agentPlatform(location: 'us-central1')..appCheck = _appCheck,
      );
    } finally {
      ref.delete().ignore();
    }
  }

  static String videoMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'mov':
      case 'qt':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case '3gp':
        return 'video/3gpp';
      case 'mkv':
        return 'video/x-matroska';
      default:
        return 'video/mp4';
    }
  }

  static String imageMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'heif':
        return 'image/heif';
      default:
        return 'image/jpeg';
    }
  }
}
