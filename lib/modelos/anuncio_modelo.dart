import 'package:cloud_firestore/cloud_firestore.dart';

/// Anúncio enviado pelo administrador a todos os jogadores.
class AnuncioModelo {
  final String id;
  final String titulo;
  final String mensagem;
  final DateTime data;

  AnuncioModelo({
    required this.id,
    required this.titulo,
    required this.mensagem,
    required this.data,
  });

  factory AnuncioModelo.fromMap(String id, Map<String, dynamic> map) {
    return AnuncioModelo(
      id: id,
      titulo: map['titulo'] ?? '',
      mensagem: map['mensagem'] ?? '',
      data: (map['data'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
