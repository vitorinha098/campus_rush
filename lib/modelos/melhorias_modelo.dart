/// Loja "O Meu Campus": os créditos ECTS apanhados nas corridas compram
/// melhorias em 4 edifícios. Cada edifício tem 3 níveis e dá uma vantagem
/// na corrida. Fica guardado em `progresso/{uid}.melhorias`.
enum Edificio {
  biblioteca(
    nome: 'Biblioteca',
    icone: '📚',
    efeito: '+3 s de tempo em todos os níveis',
  ),
  ginasio(
    nome: 'Ginásio',
    icone: '👟',
    efeito: 'Recuperas mais depressa depois de tropeçar',
  ),
  residencia(
    nome: 'Residência',
    icone: '🏠',
    efeito: 'Começas 15 m mais perto da sala',
  ),
  cafetaria(
    nome: 'Cafetaria',
    icone: '☕',
    efeito: '+5% de créditos dourados',
  );

  const Edificio({required this.nome, required this.icone, required this.efeito});

  final String nome;
  final String icone;
  final String efeito; // por nível

  static const int nivelMaximo = 3;

  /// Preço para subir do nível [nivelAtual] para o seguinte.
  static const List<int> precos = [20, 50, 100];

  /// null se já está no nível máximo.
  static int? precoProximoNivel(int nivelAtual) =>
      nivelAtual >= nivelMaximo ? null : precos[nivelAtual];
}

class MelhoriasModelo {
  final Map<Edificio, int> niveis;

  const MelhoriasModelo([this.niveis = const {}]);

  int nivel(Edificio e) => niveis[e] ?? 0;

  // ---------- Efeitos na corrida ----------

  /// Segundos extra em cada nível (Biblioteca).
  double get tempoExtra => 3.0 * nivel(Edificio.biblioteca);

  /// Segundos para recuperar a velocidade depois de tropeçar (Ginásio):
  /// 2,0 s → 1,6 → 1,2 → 0,8.
  double get tempoRecuperacao => 2.0 - 0.4 * nivel(Edificio.ginasio);

  /// Metros de avanço no início de cada nível (Residência).
  double get metrosIniciais => 15.0 * nivel(Edificio.residencia);

  /// Probabilidade de um crédito ser dourado (Cafetaria): 10% → 25%.
  double get probabilidadeDourada => 0.10 + 0.05 * nivel(Edificio.cafetaria);

  // ---------- Regras da loja ----------

  /// Pode comprar o próximo nível de [e] com este [saldo]?
  bool podeComprar(Edificio e, int saldo) {
    final preco = Edificio.precoProximoNivel(nivel(e));
    return preco != null && saldo >= preco;
  }

  Map<String, int> toMap() => {for (final e in Edificio.values) e.name: nivel(e)};

  factory MelhoriasModelo.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const MelhoriasModelo();
    return MelhoriasModelo({
      for (final e in Edificio.values)
        e: ((map[e.name] as num?)?.toInt() ?? 0).clamp(0, Edificio.nivelMaximo),
    });
  }
}
