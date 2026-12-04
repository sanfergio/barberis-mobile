import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

const azulEscuro = Color(0xFF0F172A);
const dourado = Color(0xFFD4AF37);
const cinza = Color(0xFF334155);
const branco = Color(0xFFFFFFFF);

ThemeData temaBarbearia() {
  final esquema = ColorScheme.light(
    primary: azulEscuro,
    onPrimary: branco,
    secondary: dourado,
    onSecondary: azulEscuro,
    surface: branco,
    onSurface: cinza,
  );
  final texto = GoogleFonts.interTextTheme().apply(
    bodyColor: cinza,
    displayColor: cinza,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: branco,
    appBarTheme: const AppBarTheme(
      backgroundColor: azulEscuro,
      foregroundColor: branco,
    ),
    textTheme: texto.copyWith(
      headlineSmall: GoogleFonts.poppins(
        fontWeight: FontWeight.w700,
        fontSize: 24,
        color: azulEscuro,
      ),
    ),
  );
}
