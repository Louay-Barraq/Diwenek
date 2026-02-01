import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/poem_entity.dart';
import '../../domain/repositories/extraction_repository.dart';
import '../../data/repositories/gemini_extraction_repository.dart';

// State to hold both the selected image and the extraction result
class ExtractionState {
  final File? imageFile;
  final AsyncValue<PoemEntity?> extractionResult;

  const ExtractionState({
    this.imageFile,
    this.extractionResult = const AsyncData(null),
  });

  ExtractionState copyWith({
    File? imageFile,
    AsyncValue<PoemEntity?>? extractionResult,
  }) {
    return ExtractionState(
      imageFile: imageFile ?? this.imageFile,
      extractionResult: extractionResult ?? this.extractionResult,
    );
  }
}

// Provider for the Repository
final extractionRepositoryProvider = Provider<ExtractionRepository>((ref) {
  return GeminiExtractionRepository();
});

// Provider for the ViewModel
final extractionProvider =
    StateNotifierProvider<ExtractionNotifier, ExtractionState>((ref) {
  return ExtractionNotifier(ref.read(extractionRepositoryProvider));
});

class ExtractionNotifier extends StateNotifier<ExtractionState> {
  final ExtractionRepository _repository;
  final ImagePicker _picker = ImagePicker();

  ExtractionNotifier(this._repository) : super(const ExtractionState());

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      state = state.copyWith(
        imageFile: File(pickedFile.path),
        extractionResult: const AsyncData(null), // Reset result
      );
      // Automatically start extraction when image is picked?
      // For now, let's keep it manual or auto called from the page.
      // Let's allow the page to decide when to call extraction.
    }
  }

  void reset() {
    state = const ExtractionState();
  }

  Future<void> extractPoetry() async {
    final image = state.imageFile;
    if (image == null) return;

    state = state.copyWith(extractionResult: const AsyncLoading());

    final result = await _repository.extractPoetryFromImage(image);

    result.fold(
      (failure) {
        state = state.copyWith(
          extractionResult: AsyncError(failure.message, StackTrace.current),
        );
      },
      (poem) {
        state = state.copyWith(
          extractionResult: AsyncData(poem),
        );
      },
    );
  }
}
