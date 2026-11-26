import 'package:cloud_firestore/cloud_firestore.dart';
import '../modelos/utilizador_modelo.dart';

/// As 3 métricas mostradas no Dashboard de administração.
class MetricasAdmin {
  final int totalUtilizadores;
  final int totalPartidas;
  final int contasBloqueadas;

  MetricasAdmin(this.totalUtilizadores, this.totalPartidas, this.contasBloqueadas);
}

class UtilizadorServico {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lista de todas as contas, ordenadas por username.
  Future<List<UtilizadorModelo>> obterUtilizadores() async {
    final query = await _firestore.collection('users').orderBy('username').get();
    return query.docs.map((doc) => UtilizadorModelo.fromMap(doc.id, doc.data())).toList();
  }

  Future<UtilizadorModelo?> obterUtilizador(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UtilizadorModelo.fromMap(doc.id, doc.data()!);
  }

  /// Utilizadores registados, partidas jogadas e contas bloqueadas.
  Future<MetricasAdmin> obterMetricas() async {
    final utilizadores = await obterUtilizadores();
    final partidas = await _firestore.collection('scores').get();
    final bloqueadas = utilizadores.where((u) => u.isBlocked).length;
    return MetricasAdmin(utilizadores.length, partidas.docs.length, bloqueadas);
  }

  Future<void> bloquearConta(String uid) {
    return _firestore.collection('users').doc(uid).update({'isBlocked': true});
  }

  Future<void> desbloquearConta(String uid) {
    return _firestore.collection('users').doc(uid).update({'isBlocked': false});
  }
}
