import 'package:flutter/material.dart';

/// Paleta pixel art do Campus Rush ("Sweetie 16"), a mesma usada nos sprites
/// (ver ferramentas/gerar_sprites.py). Usar estas cores em vez de Colors.*
/// para a app inteira ter o mesmo aspeto.
class CoresPixel {
  CoresPixel._();

  static const Color fundo = Color(0xFF1A1C2C);
  static const Color painel = Color(0xFF333C57);
  static const Color painelClaro = Color(0xFF566C86);
  static const Color texto = Color(0xFFF4F4F4);
  static const Color textoSuave = Color(0xFF94B0C2);
  static const Color azul = Color(0xFF3B5DC9);
  static const Color azulClaro = Color(0xFF41A6F6);
  static const Color ciano = Color(0xFF73EFF7);
  static const Color amarelo = Color(0xFFFFCD75);
  static const Color laranja = Color(0xFFEF7D57);
  static const Color vermelho = Color(0xFFB13E53);
  static const Color verde = Color(0xFF38B764);
  static const Color verdeClaro = Color(0xFFA7F070);
  static const Color roxo = Color(0xFF5D275D);
}

/// Letra dos títulos (estilo arcade). Tem caracteres muito largos:
/// usar só em textos curtos (títulos, números, botões).
const String fonteTitulo = 'PressStart2P';

/// Letra do resto do texto (pixel, mas legível).
const String fonteTexto = 'PixelifySans';

/// Estilo para títulos curtos em pixel art. Sem [cor], usa a cor do texto
/// do tema (clara no tema escuro, escura no tema claro).
TextStyle estiloTitulo({double tamanho = 14, Color? cor}) =>
    TextStyle(fontFamily: fonteTitulo, fontSize: tamanho, color: cor, height: 1.4);

/// Cantos quase retos + contorno: dá o aspeto "pixel" aos cartões e botões.
const _cantos = BorderRadius.all(Radius.circular(2));

/// Tema pixel art da app. [claro] = versão de dia (fundo claro), escolhida
/// nas Definições (Elemento 1). O ecrã de jogo usa sempre o tema escuro.
ThemeData temaPixel({bool claro = false}) {
  final base = claro ? ThemeData.light(useMaterial3: true) : ThemeData.dark(useMaterial3: true);

  final fundo = claro ? CoresPixel.texto : CoresPixel.fundo;
  final painel = claro ? const Color(0xFFDDE5EE) : CoresPixel.painel;
  final borda = claro ? CoresPixel.textoSuave : CoresPixel.painelClaro;
  final texto = claro ? CoresPixel.fundo : CoresPixel.texto;
  final destaque = claro ? CoresPixel.azul : CoresPixel.amarelo; // títulos
  final ligacao = claro ? CoresPixel.azul : CoresPixel.ciano; // botões de texto

  return base.copyWith(
    scaffoldBackgroundColor: fundo,
    colorScheme: base.colorScheme.copyWith(
      primary: claro ? CoresPixel.azul : CoresPixel.azulClaro,
      onPrimary: claro ? CoresPixel.texto : CoresPixel.fundo,
      primaryContainer: painel,
      onPrimaryContainer: texto,
      secondary: claro ? CoresPixel.laranja : CoresPixel.amarelo,
      onSecondary: CoresPixel.fundo,
      secondaryContainer: painel,
      onSecondaryContainer: texto,
      surface: painel,
      onSurface: texto,
      error: CoresPixel.vermelho,
    ),
    textTheme: base.textTheme
        .apply(fontFamily: fonteTexto, bodyColor: texto, displayColor: texto)
        .copyWith(
          headlineMedium: estiloTitulo(tamanho: 18, cor: texto),
          headlineSmall: estiloTitulo(tamanho: 15, cor: texto),
          titleLarge: estiloTitulo(tamanho: 14, cor: texto),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: fundo,
      foregroundColor: texto,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: estiloTitulo(tamanho: 13, cor: destaque),
    ),
    cardTheme: CardThemeData(
      color: painel,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: _cantos,
        side: BorderSide(color: borda, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: CoresPixel.azul,
        foregroundColor: CoresPixel.texto,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: const RoundedRectangleBorder(
          borderRadius: _cantos,
          side: BorderSide(color: CoresPixel.fundo, width: 3),
        ),
        textStyle: estiloTitulo(tamanho: 10),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: _cantos),
        textStyle: estiloTitulo(tamanho: 10),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ligacao,
        side: BorderSide(color: ligacao, width: 2),
        shape: const RoundedRectangleBorder(borderRadius: _cantos),
        textStyle: estiloTitulo(tamanho: 10),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ligacao,
        textStyle: const TextStyle(fontFamily: fonteTexto, fontSize: 16),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: _cantos),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(shape: const RoundedRectangleBorder(borderRadius: _cantos)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: painel,
      border: const OutlineInputBorder(borderRadius: _cantos),
      enabledBorder: OutlineInputBorder(
        borderRadius: _cantos,
        borderSide: BorderSide(color: borda, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: _cantos,
        borderSide: BorderSide(color: ligacao, width: 2),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: CoresPixel.painel,
      contentTextStyle: TextStyle(fontFamily: fonteTexto, fontSize: 16, color: CoresPixel.texto),
      shape: RoundedRectangleBorder(
        borderRadius: _cantos,
        side: BorderSide(color: CoresPixel.amarelo, width: 2),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: ligacao),
    dividerTheme: DividerThemeData(color: borda),
  );
}
