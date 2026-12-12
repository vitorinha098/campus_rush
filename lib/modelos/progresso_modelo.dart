/// Progresso de um jogador (B7: progresso guardado no backend).
/// Documento Firestore: `progresso/{uid}`
/// ```
/// {
///   desbloqueado: 3,                 // nível mais alto que pode jogar
///   moedasEcts: 120,                 // saldo para a loja "O Meu Campus" (Elem. 3)
///   niveis: { "1": {estrelas: 3, melhor: 830}, "2": {...} },
///   melhorias: { biblioteca: 1, ginasio: 0, residencia: 2, cafetaria: 0 }
/// }
/// ```
library;

import 'melhorias_modelo.dart';

class ProgressoModelo {
  final int desbloqueado;
  final int moedasEcts;
  final Map<int, ResultadoNivel> niveis;
  final MelhoriasModelo melhorias;

  const ProgressoModelo({
    this.desbloqueado = 1,
    this.moedasEcts = 0,
    this.niveis = const {},
    this.melhorias = const MelhoriasModelo(),
  });

  /// Soma do melhor resultado de cada nível: é o valor da leaderboard.
  int get pontuacaoTotal => niveis.values.fold(0, (soma, n) => soma + n.melhor);

  int get totalEstrelas => niveis.values.fold(0, (soma, n) => soma + n.estrelas);

  int melhorDoNivel(int nivel) => niveis[nivel]?.melhor ?? 0;

  int estrelasDoNivel(int nivel) => niveis[nivel]?.estrelas ?? 0;

  bool estaDesbloqueado(int nivel) => nivel <= desbloqueado;

  factory ProgressoModelo.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const ProgressoModelo();
    final brutos = (map['niveis'] as Map<String, dynamic>?) ?? {};
    return ProgressoModelo(
      desbloqueado: (map['desbloqueado'] as num?)?.toInt() ?? 1,
      moedasEcts: (map['moedasEcts'] as num?)?.toInt() ?? 0,
      niveis: {
        for (final e in brutos.entries)
          if (int.tryParse(e.key) != null)
            int.parse(e.key): ResultadoNivel.fromMap(e.value as Map<String, dynamic>),
      },
      melhorias: MelhoriasModelo.fromMap(map['melhorias'] as Map<String, dynamic>?),
    );
  }
}

class ResultadoNivel {
  final int estrelas;
  final int melhor;

  const ResultadoNivel({required this.estrelas, required this.melhor});

  Map<String, dynamic> toMap() => {'estrelas': estrelas, 'melhor': melhor};

  factory ResultadoNivel.fromMap(Map<String, dynamic> map) => ResultadoNivel(
        estrelas: (map['estrelas'] as num?)?.toInt() ?? 0,
        melhor: (map['melhor'] as num?)?.toInt() ?? 0,
      );
}
