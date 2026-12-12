/// Parâmetros que o Administrador pode alterar remotamente sem publicar
/// nova versão da app (B8). Documento Firestore: `game_config/current`.
class ConfiguracaoJogoModelo {
  /// Velocidade do nível 1, em píxeis por segundo (os níveis seguintes multiplicam-na).
  final double baseSpeed;

  /// Intervalo de referência entre obstáculos (1.2 = normal; menor = mais obstáculos).
  final double spawnRate;

  /// Segundos extra dados em todos os níveis (ex.: evento "semana de exames").
  final double tempoExtra;

  const ConfiguracaoJogoModelo({
    required this.baseSpeed,
    required this.spawnRate,
    required this.tempoExtra,
  });

  Map<String, dynamic> toMap() => {
        'baseSpeed': baseSpeed,
        'spawnRate': spawnRate,
        'tempoExtra': tempoExtra,
      };

  /// `as num` aceita tanto 200 como 200.0 (o admin pode gravar qualquer um).
  factory ConfiguracaoJogoModelo.fromMap(Map<String, dynamic> map) {
    return ConfiguracaoJogoModelo(
      baseSpeed: (map['baseSpeed'] as num?)?.toDouble() ?? 200.0,
      spawnRate: (map['spawnRate'] as num?)?.toDouble() ?? 1.2,
      tempoExtra: (map['tempoExtra'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
