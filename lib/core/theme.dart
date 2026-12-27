import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kGreen = Color(0xFF1F5C45);
const kGreenDark = Color(0xFF16402F);
const kGreenSoft = Color(0xFFDCEFE5);
const kCream = Color(0xFFFAF6EC);
const kPeach = Color(0xFFFCE6D2);
const kOrange = Color(0xFFF4A261);
const kInk = Color(0xFF1B2B24);

ThemeData buildTheme({
  Brightness brightness = Brightness.light,
  bool highContrast = false,
}) {
  final dark = brightness == Brightness.dark;
  final ink = dark
      ? const Color(0xFFEAF2EC)
      : (highContrast ? Colors.black : kInk);
  final surface = dark ? const Color(0xFF1B2923) : Colors.white;
  final scaffold = dark ? const Color(0xFF111B16) : kCream;
  final line = dark
      ? const Color(0xFF2F4338)
      : (highContrast ? const Color(0xFF7A7560) : const Color(0xFFE5E0D2));
  final soft = dark ? const Color(0xFF223A2F) : kGreenSoft;
  final btn = dark ? const Color(0xFF2E7D5B) : kGreen;

  final scheme = ColorScheme.fromSeed(
    seedColor: kGreen,
    brightness: brightness,
  ).copyWith(primary: btn, surface: surface, onSurface: ink);

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffold,
  );

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.dmSans().fontFamily,
      bodyColor: ink,
      displayColor: ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffold,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: ink,
      centerTitle: false,
    ),
    dividerColor: line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(btn, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: btn,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? btn
            : (dark ? const Color(0xFF3A4A41) : const Color(0xFFCFCABB)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: soft,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      showDragHandle: true,
    ),
  );
}
