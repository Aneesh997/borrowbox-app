import 'package:flutter/material.dart';
import 'screens/auth/auth_gate.dart';
import 'theme_mode_controller.dart';
import 'ui/borrowbox_ui.dart';

class BorrowBoxApp extends StatefulWidget {
  // Creates the root app widget with Firebase startup status.
  const BorrowBoxApp(
      {super.key, required this.firebaseReady, this.startupError});
  final bool firebaseReady;
  final String? startupError;
  static const seed = BorrowBoxUi.primary;

  @override
  State<BorrowBoxApp> createState() => _BorrowBoxAppState();
}

class _BorrowBoxAppState extends State<BorrowBoxApp> {
  final _themeController = ThemeModeController();

  @override
  // Releases the theme controller when the root app is removed.
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  // Builds MaterialApp and refreshes it whenever the selected theme changes.
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _themeController,
        builder: (context, _) => ThemeModeScope(
          controller: _themeController,
          child: MaterialApp(
            title: 'BorrowBox',
            debugShowCheckedModeBanner: false,
            themeMode: _themeController.mode,
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: BorrowBoxApp.seed,
                brightness: Brightness.dark,
                primary: BorrowBoxUi.primaryLight,
                secondary: BorrowBoxUi.secondary,
                tertiary: BorrowBoxUi.tertiary,
                surface: BorrowBoxUi.darkSurface,
              ),
              scaffoldBackgroundColor: BorrowBoxUi.darkSurface,
              textTheme: ThemeData.dark().textTheme.apply(
                    bodyColor: const Color(0xFFF2FBF7),
                    displayColor: const Color(0xFFFFFFFF),
                  ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                centerTitle: false,
                foregroundColor: Colors.white,
                titleTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              cardTheme: CardThemeData(
                color: BorrowBoxUi.darkCard,
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: BorrowBoxUi.darkLine),
                ),
              ),
              navigationBarTheme: NavigationBarThemeData(
                backgroundColor: BorrowBoxUi.darkCard,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                height: 74,
                indicatorColor: const Color(0xFF1F473B),
                iconTheme:
                    WidgetStateProperty.resolveWith((states) => IconThemeData(
                          color: states.contains(WidgetState.selected)
                              ? const Color(0xFF7BE2C2)
                              : const Color(0xFFC2D3CC),
                        )),
                labelTextStyle:
                    WidgetStateProperty.resolveWith((states) => TextStyle(
                          fontSize: 11.5,
                          color: states.contains(WidgetState.selected)
                              ? const Color(0xFFB6F3DC)
                              : const Color(0xFFC2D3CC),
                          fontWeight: states.contains(WidgetState.selected)
                              ? FontWeight.w800
                              : FontWeight.w600,
                        )),
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: BorrowBoxUi.darkCard,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              listTileTheme: const ListTileThemeData(
                textColor: Color(0xFFF2FBF7),
                iconColor: Color(0xFFC2D3CC),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: BorrowBoxUi.darkCard,
                hintStyle: const TextStyle(color: Color(0xFFC2D3CC)),
                labelStyle: const TextStyle(color: Color(0xFFD8E8E1)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: BorrowBoxUi.darkLine)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                        color: BorrowBoxUi.primaryLight, width: 1.6)),
              ),
            ),
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: BorrowBoxApp.seed,
                primary: BorrowBoxUi.primary,
                secondary: BorrowBoxUi.secondary,
                tertiary: BorrowBoxUi.tertiary,
                surface: BorrowBoxUi.surface,
              ),
              scaffoldBackgroundColor: BorrowBoxUi.surface,
              textTheme: ThemeData.light().textTheme.apply(
                    bodyColor: BorrowBoxUi.ink,
                    displayColor: BorrowBoxUi.ink,
                  ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                centerTitle: false,
                foregroundColor: BorrowBoxUi.ink,
                titleTextStyle: TextStyle(
                  color: BorrowBoxUi.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              cardTheme: CardThemeData(
                color: Colors.white,
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: BorrowBoxUi.line),
                ),
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              navigationBarTheme: NavigationBarThemeData(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                height: 74,
                indicatorColor: BorrowBoxUi.mint,
                iconTheme:
                    WidgetStateProperty.resolveWith((states) => IconThemeData(
                          color: states.contains(WidgetState.selected)
                              ? BorrowBoxUi.primary
                              : BorrowBoxUi.muted,
                        )),
                labelTextStyle:
                    WidgetStateProperty.resolveWith((states) => TextStyle(
                          fontSize: 11.5,
                          color: states.contains(WidgetState.selected)
                              ? BorrowBoxUi.primary
                              : BorrowBoxUi.muted,
                          fontWeight: states.contains(WidgetState.selected)
                              ? FontWeight.w800
                              : FontWeight.w600,
                        )),
              ),
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                backgroundColor: BorrowBoxUi.primary,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              snackBarTheme: SnackBarThemeData(
                behavior: SnackBarBehavior.floating,
                backgroundColor: BorrowBoxUi.ink,
                contentTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: BorrowBoxUi.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: BorrowBoxUi.primary,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFBBD8CE)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                hintStyle: const TextStyle(color: Color(0xFF83978F)),
                labelStyle: const TextStyle(color: BorrowBoxUi.muted),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: BorrowBoxUi.line)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                        color: BorrowBoxUi.primary, width: 1.6)),
              ),
            ),
            home: AuthGate(
              firebaseReady: widget.firebaseReady,
              startupError: widget.startupError,
            ),
          ),
        ),
      );
}
