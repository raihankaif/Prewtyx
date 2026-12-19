read is  ADS.md
## UI & Icon Rules (Zero Tolerance for AI Slop)
- **STRICTLY NO EMOJIS:** Never use emojis anywhere inside the codebase (UI text, components, comments, logs, or placeholders). Emojis cause encoding and rendering issues.
- **Use SVGs Instead:** Always use clean inline SVGs, standard SVG icon libraries, or proper vector markup instead of emojis.
- **No Redundant Bloat:** Do not create unnecessary helper files, duplicate mock data scripts, or unstructured utility clutter. Keep files modular and clean.

---

## Project Skills Summary (`.agents/skills/`)

The summaries below capture the core rules, architecture, and patterns from `.agents/skills/` so they can be referenced directly without re-reading every skill file.

### 1. Flutter Architecture (`flutter-apply-architecture-best-practices`)
*Source: `.agents/skills/flutter-apply-architecture-best-practices/SKILL.md`*

- **Layered Architecture (Strict Separation of Concerns):** Never mix UI rendering, business logic, and data fetching.
  - **UI Layer (MVVM):**
    - **Views:** Lean, reusable widgets. Restrict logic in Views to UI-only concerns (animations, layout constraints, simple routing). Listen to ViewModels with `ListenableBuilder` or `AnimatedBuilder`.
    - **ViewModels:** Extend `ChangeNotifier` (or `Listenable`). Manage UI state and user interactions, expose immutable state snapshots and command methods, and receive Repositories/Use Cases via constructor injection.
  - **Data Layer (Repository Pattern — Single Source of Truth):**
    - **Services:** Stateless wrappers around external APIs (HTTP clients, local DBs, platform plugins) returning raw API models or `Result` wrappers.
    - **Repositories:** Consume one or more Services, transform raw API models into clean Domain Models, handle caching, offline sync, and retries, and expose Domain Models to ViewModels.
  - **Logic Layer (Domain — Optional):**
    - **Use Cases:** Add only when complex business logic clutters a ViewModel or must be shared across multiple ViewModels; sit between ViewModels and Repositories.
- **Project Structure (Hybrid: UI by feature, Data/Domain by type):**
  - `lib/data/{models,repositories,services}/`
  - `lib/domain/{models,use_cases}/`
  - `lib/ui/core/` (shared widgets, themes, typography)
  - `lib/ui/features/[feature_name]/{view_models,views}/`
- **Feature Implementation Workflow:**
  1. Define immutable Domain Models (`freezed` or `built_value`).
  2. Implement Services for external API/storage communication.
  3. Implement Repositories to consume Services and return Domain Models.
  4. Add a Use Case only if complex transformation or cross-repository logic is needed; skip for simple CRUD.
  5. Implement the ViewModel (`ChangeNotifier`, injected dependencies, immutable state, command methods).
  6. Implement the View (`ListenableBuilder` / `AnimatedBuilder`).
  7. Register Service, Repository, and ViewModel in DI (`provider` or `get_it`).
  8. Run unit tests for ViewModel and Repository in a fix-and-retest loop until passing.

### 2. Android Mobile Design & Material 3 (`mobile-android-design`)
*Sources: `.agents/skills/mobile-android-design/SKILL.md`, `references/details.md`, `references/android-navigation.md`, `references/compose-components.md`, `references/material3-theming.md`*

- **Core Best Practices & Pitfalls:**
  - Always access colors, typography, and shapes via `MaterialTheme.colorScheme`, `MaterialTheme.typography`, and `MaterialTheme.shapes` (ensures dark mode & dynamic color support; wrap all composables in `MaterialTheme`).
  - Support dynamic color on Android 12+ (`Build.VERSION_CODES.S` via `dynamicDarkColorScheme` / `dynamicLightColorScheme`) with custom `lightColorScheme` / `darkColorScheme` fallbacks.
  - **Accessibility & State:** Provide `contentDescription` on interactive/meaningful elements, enforce minimum 48dp touch targets, hoist state for reusability/testability, use `remember` (and `rememberSaveable` across configuration changes), and include multi-config `@Preview`s.
  - **Performance & Lifecycle:** Use `LazyColumn` / `LazyVerticalGrid` (with stable `key`s) instead of `Column` for long lists; avoid unstable lambdas to prevent unnecessary recompositions; cancel coroutines / clean up in `DisposableEffect`.
- **Theming & Adaptive Layouts (`material3-theming.md`):**
  - **Color Roles:** `primary`/`primaryContainer` (key actions/containers), `secondary` (tonal/secondary actions), `tertiary` (contrast accents), `error`/`errorContainer` (destructive actions), `surfaceVariant`/`outline`. Use `staticCompositionLocalOf` + `CompositionLocalProvider` (e.g., `LocalExtendedColors`) for custom semantic colors (`success`, `warning`).
  - **Typography & Shapes:** Full M3 `Typography` scale (`display*`, `headline*`, `title*`, `body*`, `label*`) with custom/variable fonts (`FontVariation`); `Shapes` scale (`extraSmall` 4dp, `small` 8dp, `medium` 12dp, `large` 16dp, `extraLarge` 28dp); tonal & shadow elevation levels 0–5.
  - **Responsive & Foldable Layouts:** Branch on `WindowWidthSizeClass`: `Compact` -> bottom `NavigationBar` + single column; `Medium` -> `NavigationRail`; `Expanded` -> `PermanentNavigationDrawer` + multi-pane. Adapt to foldables via `LocalFoldingFeature` (`HALF_OPENED` tabletop vs `VERTICAL` book mode).
- **Navigation Compose (`android-navigation.md`):**
  - **Type-Safe Routes:** Use `navigation-compose` + `kotlinx-serialization` (`@Serializable` objects/data classes, `backStackEntry.toRoute<T>()`).
  - **Bottom Nav (`NavigationBar`):** Navigate with `popUpTo(navController.graph.findStartDestination().id) { saveState = true }`, `launchSingleTop = true`, and `restoreState = true`; support counts with `BadgedBox`/`Badge`.
  - **Drawers & Rails:** `ModalNavigationDrawer` + `ModalDrawerSheet` for compact/medium screens; `PermanentNavigationDrawer` for tablets; `NavigationRail` for medium widths.
  - **Deep Links & Nested Graphs:** Configure `navDeepLink<Route>(basePath = ...)` + `navController.handleDeepLink(intent)` / `onNewIntent`; group subflows with `navigation<GraphRoute>(startDestination = ...)`.
  - **Events, Back & Transitions:** Emit one-shot navigation events from ViewModels via `SharedFlow`; intercept back presses with `BackHandler`; customize `enterTransition`, `exitTransition`, `popEnterTransition`, and `popExitTransition` on `NavHost` or `composable`.
- **Compose Component Patterns (`compose-components.md`):**
  - **Lists:** `LazyColumn` with `key`, `PullToRefreshBox`, `SwipeToDismissBox`, `stickyHeader`.
  - **Forms & Controls:** `OutlinedTextField` (`isError`, `supportingText`, `KeyboardOptions`, `VisualTransformation`), `SearchBar`, `Switch`, `RadioButton` (`Role.RadioButton`), `ExposedDropdownMenuBox`.
  - **Overlays & Loading:** `AlertDialog`, `ModalBottomSheet` (`rememberModalBottomSheetState`), `DatePickerDialog` / `TimePicker`, `CircularProgressIndicator` / `LinearProgressIndicator`, skeleton shimmer (`rememberInfiniteTransition`), and `AsyncState<T>` (`Loading` / `Success` / `Error` with retry).
  - **Animations:** `AnimatedVisibility` (`expandVertically`/`fadeIn`), `AnimatedContent` (`SizeTransform`), and gesture-driven drag (`pointerInput` + `detectHorizontalDragGestures` + `animateFloatAsState` spring).
