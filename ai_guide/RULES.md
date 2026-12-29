# Midad Library (مِدَادْ) — Project Architecture & AI Coding Rules

**Package Name:** `midad_project`  
**Architecture:** Feature-first Clean/Modular Flutter + **BLoC** (`flutter_bloc`)  
**Routing:** `Navigator` with `onGenerateRoute` (`core/routing/app_router.dart`)  
**Networking:** `Dio` (`core/network/dio_client.dart`)  
**Storage:** `SharedPreferences` (`CacheService`) for non-sensitive data, `FlutterSecureStorage` (`SecureStorageService`) for tokens.  
**Localization:** `easy_localization` (RTL Arabic & LTR English)  
**Design System:** Material Design 3 (M3) — Light Mode: Manuscript & Parchment | Dark Mode: Warm Espresso Charcoal (NO pure black, NO color inversion, NO pink/salmon accents).

---

## Mandatory Rules for ALL AI Assistants (FreeBuff, GitHub Copilot, Antigravity)

1. **NEVER use raw `Scaffold`:** Always wrap pages with `ParchmentScaffold` from `package:midad_project/core/widgets/parchment_scaffold.dart`.
2. **NEVER hardcode colors:** Always use `context.colors` (`ColorScheme`) or `AppColors` (`core/resources/app_colors.dart`). Never use `Colors.black`, `Colors.white`, or hardcoded hex values inside UI screens.
3. **NEVER hardcode text strings:** Every visible string (titles, labels, buttons, hints, errors, dialogs) MUST use a key from `AppStrings` (`core/constants/app_strings.dart`) with `.tr()` from `easy_localization`.
4. **ALWAYS reuse Core Widgets:**
   - Buttons → `MidadButton`
   - Text Inputs → `MidadTextField`
   - Book Items → `BookCard`
   - Loading / Empty / Error / SnackBars → `MidadLoadingWidget`, `MidadEmptyWidget`, `MidadErrorWidget`, `MidadSnackBar`
   - Dialogs & BottomSheets → `MidadDialogs`
   - Success Screen → `SuccessPage` (pass `SuccessPageArgs` via `AppRoutes.success`)
5. **ALWAYS reuse Decorations & Extensions:**
   - Use `AppDecorations` (`core/theme/app_decorations.dart`) for manuscript brass borders and tonal dark cards.
   - Use `context.colors`, `context.textTheme`, `context.isDark`, `context.pushNamed(...)` from `core/extensions/context_extensions.dart`.
6. **Validation & Business Constraints:**
   - Login uses a **Syrian mobile number** (10 digits: `093`, `094`, `095`, `096`, `098`, `099`) via `AppValidators.validateSyrianPhone`.
   - Booking requires: (a) a valid **Return Date** AND (b) exactly one `PaymentMethod` (`cashOnDelivery`, `mtn`, `syriatel`).
   - Wallet phone validation: `MTN` (`094`, `095`, `096`) and `Syriatel` (`093`, `098`, `099`) via `AppValidators.validateWalletPhone`.
7. **Strict Layer Separation:**
   - **UI (FreeBuff):** Pure widgets + callbacks + dummy/model props. NO `Dio`, NO `SharedPreferences`, NO business logic.
   - **Services (Copilot):** Use `DioClient` and return user-defined `Models`. Catch errors via `ApiException`.
   - **BLoC (Antigravity):** Register Services & BLoCs in `core/di/service_locator.dart` (`sl`). Connect UI via `BlocConsumer` / `BlocBuilder` / `BlocListener`.
8. **Responsiveness & Overflow Prevention:**
   - Wrap scrollable/form screens with `SingleChildScrollView` and `ResponsiveHelper.constrainForm(...)`.
   - Use `ResponsiveHelper.gridCrossAxisCount(context)` and `ResponsiveHelper.bookGridAspectRatio(context)` for all book grids.
   - Always guard `Row` children with `Expanded` or `Flexible` to prevent `RenderFlex` overflow on small screens.
9. **Date Formatting:**
   - NEVER format dates manually in UI screens. Always use `DateFormatter.formatDisplayDate(context, date)` for display (`8 كانون الثاني` in current year, `8 كانون الأول - 2027` in another year) and `DateFormatter.toApiDate(date)` for API payloads.
```[cite: 48]