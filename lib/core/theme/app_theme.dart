import 'package:material_ui/material_ui.dart';

const bodyFont = 'ChakraPetch';
const ink = Color(0xff101426),
    panel = Color(0xff1c2540),
    line = Color(0xff394967),
    gold = Color(0xffffcf75),
    mint = Color(0xff73e9c4),
    paper = Color(0xfffff2da),
    muted = Color(0xffb1bfda),
    coral = Color(0xffff9180);
const gap = SizedBox(height: 16), tiny = SizedBox(height: 8);
const pad = EdgeInsets.all(16);
const titleStyle = TextStyle(
  fontFamily: 'PixelifySans',
  fontSize: 27,
  fontWeight: FontWeight.w700,
  height: 1.18,
  color: paper,
);
const tagStyle = TextStyle(
  fontFamily: 'JetBrainsMono',
  fontSize: 12,
  letterSpacing: 0.8,
  fontWeight: FontWeight.bold,
  color: gold,
);
const small = TextStyle(
  fontFamily: bodyFont,
  fontSize: 14,
  color: muted,
  height: 1.45,
);
const codeStyle = TextStyle(
  fontFamily: 'JetBrainsMono',
  fontSize: 14,
  height: 1.6,
  color: mint,
);
const heading = TextStyle(
  fontFamily: bodyFont,
  fontSize: 18,
  fontWeight: FontWeight.w700,
  color: paper,
);

ThemeData gameTheme() => ThemeData(
  fontFamily: bodyFont,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    primary: gold,
    secondary: mint,
    surface: panel,
    onSurface: paper,
    onPrimary: ink,
    error: coral,
  ),
  scaffoldBackgroundColor: ink,
  expansionTileTheme: const ExpansionTileThemeData(
    shape: Border(),
    collapsedShape: Border(),
  ),
  appBarTheme: const AppBarThemeData(
    backgroundColor: ink,
    foregroundColor: paper,
    centerTitle: false,
    scrolledUnderElevation: 0,
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 16,
      height: 1.55,
      color: paper,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      textStyle: const TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  inputDecorationTheme: const InputDecorationThemeData(
    filled: true,
    fillColor: ink,
    border: OutlineInputBorder(),
    floatingLabelBehavior: FloatingLabelBehavior.always,
  ),
);
