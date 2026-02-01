import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/poem_entity.dart';

abstract class ExtractionRepository {
  /// Extracts poetry from an image file.
  /// Returns a [PoemEntity] on success, or a [Failure] on error.
  Future<Either<Failure, PoemEntity>> extractPoetryFromImage(File imageFile, {String? apiKey});
}
