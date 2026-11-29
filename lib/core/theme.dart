import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

const kGreen = Color(0xFF1F5C45);
const kGreenDark = Color(0xFF16402F);
const kGreenSoft = Color(0xFFDCEFE5);
const kCream = Color(0xFFFAF6EC);
const kPeach = Color(0xFFFCE6D2);
const kOrange = Color(0xFFF4A261);
const kInk = Color(0xFF1B2B24);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen),
    scaffoldBackgroundColor: kCream,
  );
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );

  return base.copyWith(
    textTheme: GoogleFonts.dmSansTextTheme(base.textTheme)
        .apply(bodyColor: kInk, displayColor: kInk),
    appBarTheme: const AppBarTheme(
      backgroundColor: kCream,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: kInk,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(const Color(0xFFE5E0D2)),
      enabledBorder: border(const Color(0xFFE5E0D2)),
      focusedBorder: border(kGreen, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kGreenSoft,
    ),
  );
}
