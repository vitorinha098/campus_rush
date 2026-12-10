import 'package:cloud_firestore/cloud_firestore.dart';

import '../modelos/utilizador_modelo.dart';
import '../utils/regras_admin.dart';

/// Os indicadores mostrados no Dashboard de administração (RC4: pelo menos 3).
class MetricasAdmin {
  final int totalUtilizadores;
  final int registosUltimaSemana;
  final int totalPartidas;
  final int contasBloqueadas;

  MetricasAdmin(
    this.totalUtilizadores,
    this.registosUltimaSemana,
    this.totalPartidas,
    this.contasBloqueadas,
  );
}

class UtilizadorServico {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lista de todas as contas, ordenadas por username.
  Future<List<UtilizadorModelo>> obterUtilizadores() async {
    // Sem orderBy no Firestore: assim aparecem também contas sem username.
    final query = await _firestore.collection('users').get();
    final lista = query.docs.map((doc) => UtilizadorModelo.fromMap(doc.id, doc.data())).toList();
    lista.sort((a, b) => a.username.toLowerCase().compareTo(b.username.toLowerCase()));
    return lista;
  }

  Future<UtilizadorModelo?> obterUtilizador(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UtilizadorModelo.fromMap(doc.id, doc.data()!);
  }

  Future<MetricasAdmin> obterMetricas() async {
    final utilizadores = await obterUtilizadores();
    final partidas = await _firestore.collection('scores').get();
    return MetricasAdmin(
      utilizadores.length,
      contarRegistosRecentes(utilizadores, DateTime.now()),
      partidas.docs.length,
      utilizadores.where((u) => u.isBlocked).length,
    );
  }

  Future<void> bloquearConta(String uid) {
    return _firestore.collection('users').doc(uid).update({'isBlocked': true});
  }

  Future<void> desbloquearConta(String uid) {
    return _firestore.collection('users').doc(uid).update({'isBlocked': false});
  }

  /// Muda o perfil de uma conta: 'player' ou 'admin'.
  Future<void> alterarPerfil(String uid, String role) {
    return _firestore.collection('users').doc(uid).update({'role': role});
  }
}
