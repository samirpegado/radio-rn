import 'package:material_ui/material_ui.dart';

const radioRnLight = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0B3A5B),
  onPrimary: Color(0xFFFFFFFF),
  secondary: Color(0xFFFF9F1C),
  onSecondary: Color(0xFF0A1622),
  tertiary: Color(0xFFC2401F),
  onTertiary: Color(0xFFFFFFFF),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  surface: Color(0xFFFFF7EA),
  onSurface: Color(0xFF0A1622),
  onSurfaceVariant: Color(0xFF4A5A68),
  surfaceContainer: Color(0xFFF6EBD6),
  outline: Color(0xFF76828C),
);

const radioRnDark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF7FD1E0),
  onPrimary: Color(0xFF06232B),
  secondary: Color(0xFFFF9F1C),
  onSecondary: Color(0xFF0A1622),
  tertiary: Color(0xFFFF8A66),
  onTertiary: Color(0xFF3A0F04),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  surface: Color(0xFF0A1622),
  onSurface: Color(0xFFEAF1F6),
  onSurfaceVariant: Color(0xFFAFC0CD),
  surfaceContainer: Color(0xFF132636),
  outline: Color(0xFF80909D),
);

ThemeData radioRnTheme(ColorScheme scheme) => ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Sora',
      scaffoldBackgroundColor: scheme.surface,
    );
