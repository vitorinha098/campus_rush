import 'package:cloud_firestore/cloud_firestore.dart';

/// Uma entrada de pontuação.
/// - Em `scores/{id}`: uma corrida (levelReached = nível jogado).
/// - Em `leaderboard/{uid}`: o total do jogador (soma do melhor de cada nível;
///   levelReached = nível mais alto concluído).
class PontuacaoModelo {
  final String id;
  final String userId;
  final String username;
  final int score;
  final int levelReached;
  final bool concluido;
  final int estrelas;
  final DateTime timestamp;

  PontuacaoModelo({
    required this.id,
    required this.userId,
    required this.username,
    required this.score,
    required this.levelReached,
    this.concluido = true,
    this.estrelas = 0,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'username': username,
        'score': score,
        'levelReached': levelReached,
        'concluido': concluido,
        'estrelas': estrelas,
        'timestamp': Timestamp.fromDate(timestamp),
      };

  factory PontuacaoModelo.fromMap(String id, Map<String, dynamic> map) {
    return PontuacaoModelo(
      id: id,
      userId: map['userId'] ?? '',
      username: map['username'] ?? 'Anónimo',
      score: (map['score'] as num?)?.toInt() ?? 0,
      levelReached: (map['levelReached'] as num?)?.toInt() ?? 1,
      concluido: map['concluido'] as bool? ?? true,
      estrelas: (map['estrelas'] as num?)?.toInt() ?? 0,
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
