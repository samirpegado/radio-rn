import 'package:material_ui/material_ui.dart';

const pdfFreeLight = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0F7A5A),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD5EDE3),
  onPrimaryContainer: Color(0xFF0A5540),
  secondary: Color(0xFF4A635A),
  onSecondary: Color(0xFFFFFFFF),
  tertiary: Color(0xFFFFD44A),
  onTertiary: Color(0xFF14201C),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  surface: Color(0xFFF6F7F2),
  onSurface: Color(0xFF14201C),
  onSurfaceVariant: Color(0xFF4F5E58),
  surfaceContainer: Color(0xFFECEFE8),
  outline: Color(0xFF74827C),
  outlineVariant: Color(0xFFD3D9D2),
);

const pdfFreeDark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF6FD3AE),
  onPrimary: Color(0xFF00382A),
  primaryContainer: Color(0xFF0A5540),
  onPrimaryContainer: Color(0xFFCDEFE1),
  secondary: Color(0xFFB1CCC1),
  onSecondary: Color(0xFF1C352D),
  tertiary: Color(0xFFFFD44A),
  onTertiary: Color(0xFF14201C),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  surface: Color(0xFF101613),
  onSurface: Color(0xFFE3E8E4),
  onSurfaceVariant: Color(0xFFB6C2BC),
  surfaceContainer: Color(0xFF1A221E),
  outline: Color(0xFF87948E),
  outlineVariant: Color(0xFF35413C),
);

ThemeData pdfFreeTheme(ColorScheme scheme) => ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: scheme.surface,
    );
