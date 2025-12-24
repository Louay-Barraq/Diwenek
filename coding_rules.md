# Coding Rules for Diwenek Project

## 1. General Principles
- **Strict Adherence:** Follow `README.md` and design images exactly.
- **Mock Data Only:** No real backend, no real OCR/Video processing. Use hardcoded data or mock services.
- **RTL & Arabic:** All UI must be Right-To-Left. Language is strictly Arabic.

## 2. Architecture: Clean Architecture + MVVM
Structure the project by features:
`lib/features/<feature_name>/`
  - `data/`: Repositories implementations, Data sources, Models (DTOs).
  - `domain/`: Entities, Repository interfaces, Usecases.
  - `presentation/`: Pages, Widgets, State Management (Riverpod Providers).

## 3. State Management
- Use **Riverpod** for all state management.
- Prefer `AsyncNotifier` or `StateNotifier` for complex state.
- Keep UI logic out of widgets; use ViewModels/Providers.

## 4. Navigation
- Use **go_router** for all navigation.
- Define routes in `lib/config/routes/`.

## 5. UI/UX
- **Material 3:** Use standard M3 widgets and theming.
- **Fonts:**
  - `Cairo` for UI elements.
  - `Amiri` or `Noto Naskh Arabic` for poetic text.
- **Responsiveness:** Ensure layout works on standard mobile screens.
- **Reusable Widgets:** Extract common UI components to `lib/core/widgets/` or `presentation/widgets/` within features.

## 6. Code Style
- **Linter:** Follow standard Flutter lints.
- **Comments:** Comment complex logic.
- **Naming:**
  - `FeatureNamePage` (e.g., `HomePage`)
  - `FeatureNameProvider`
  - `FeatureNameRepository`
- **Imports:** specific imports preferred over relative for distant files, but relative ok for same-feature.

## 7. Assets
- Store images in `assets/images/`.
- Store icons in `assets/icons/` (if SVGs).
- Define path constants in `lib/core/constants/assets.dart`.
