/// Definição dos níveis da "Corrida para a Aula" (requisito B4).
///
/// Cada nível é uma corrida contra o relógio até uma sala de aula. A cada
/// nível o estudante corre mais depressa, aparecem mais obstáculos (e de
/// tipos novos) e a margem de tempo fica mais apertada.
library;

/// Tipos de obstáculo. Os "saltáveis" podem ser evitados com um salto
/// (swipe para cima); os outros só mudando de faixa.
enum TipoObstaculo {
  poca(saltavel: true, movel: false),
  sebentas(saltavel: true, movel: false),
  sinal(saltavel: false, movel: false),
  colega(saltavel: false, movel: true),
  carrinho(saltavel: false, movel: false),
  cadeira(saltavel: false, movel: false);

  const TipoObstaculo({required this.saltavel, required this.movel});

  final bool saltavel;
  final bool movel;
}

class NivelModelo {
  final int numero;
  final String local; // onde decorre a corrida
  final String aula; // para onde o estudante vai
  final double tempoLimite; // segundos
  final double distancia; // metros até à porta da sala
  final double multVelocidade; // multiplica a velocidade base (game_config/current)
  final double intervaloSpawn; // segundos entre obstáculos/moedas
  final List<TipoObstaculo> obstaculos;

  const NivelModelo({
    required this.numero,
    required this.local,
    required this.aula,
    required this.tempoLimite,
    required this.distancia,
    required this.multVelocidade,
    required this.intervaloSpawn,
    required this.obstaculos,
  });

  /// 3 estrelas com ≥30% do tempo a sobrar, 2 com ≥15%, 1 se chegou à justa.
  int calcularEstrelas(double tempoRestante) {
    final fracao = tempoRestante / tempoLimite;
    if (fracao >= 0.30) return 3;
    if (fracao >= 0.15) return 2;
    return 1;
  }

  /// Pontos de uma corrida concluída: bónus do nível + tempo que sobrou + moedas.
  int calcularPontos({required double tempoRestante, required int moedas}) {
    return numero * 100 + (tempoRestante * 10).round() + moedas * 15;
  }
}

const List<NivelModelo> niveis = [
  NivelModelo(
    numero: 1,
    local: 'Pátio',
    aula: 'Matemática às 9h00',
    tempoLimite: 60,
    distancia: 450,
    multVelocidade: 1.0,
    intervaloSpawn: 1.2,
    obstaculos: [TipoObstaculo.poca, TipoObstaculo.sebentas],
  ),
  NivelModelo(
    numero: 2,
    local: 'Corredores',
    aula: 'Programação às 11h00',
    tempoLimite: 65,
    distancia: 600,
    multVelocidade: 1.2,
    intervaloSpawn: 1.0,
    obstaculos: [TipoObstaculo.poca, TipoObstaculo.sinal, TipoObstaculo.sebentas],
  ),
  NivelModelo(
    numero: 3,
    local: 'Anfiteatro',
    aula: 'Frequência às 14h00',
    tempoLimite: 70,
    distancia: 750,
    multVelocidade: 1.4,
    intervaloSpawn: 0.85,
    obstaculos: [
      TipoObstaculo.sinal,
      TipoObstaculo.sebentas,
      TipoObstaculo.colega,
      TipoObstaculo.cadeira,
    ],
  ),
  NivelModelo(
    numero: 4,
    local: 'Biblioteca',
    aula: 'Entrega do projeto às 23h59',
    tempoLimite: 75,
    distancia: 900,
    multVelocidade: 1.55,
    intervaloSpawn: 0.75,
    obstaculos: [
      TipoObstaculo.sebentas,
      TipoObstaculo.sinal,
      TipoObstaculo.colega,
      TipoObstaculo.carrinho,
      TipoObstaculo.cadeira,
    ],
  ),
  NivelModelo(
    numero: 5,
    local: 'Dia de Exames',
    aula: 'Exame final às 9h00',
    tempoLimite: 85,
    distancia: 1100,
    multVelocidade: 1.7,
    intervaloSpawn: 0.65,
    obstaculos: TipoObstaculo.values,
  ),
];

/// Devolve o nível pedido (1..5); valores fora do intervalo ficam nos limites.
NivelModelo nivelPorNumero(int numero) => niveis[numero.clamp(1, niveis.length) - 1];

/// Resultado de uma corrida, entregue ao ecrã no fim do jogo.
class ResultadoCorrida {
  final NivelModelo nivel;
  final bool chegouATempo;
  final double tempoRestante;
  final double distanciaPercorrida;
  final int moedas;
  final int tropecos;
  final int estrelas; // 0 se chegou atrasado
  final int pontos; // 0 se chegou atrasado

  const ResultadoCorrida({
    required this.nivel,
    required this.chegouATempo,
    required this.tempoRestante,
    required this.distanciaPercorrida,
    required this.moedas,
    required this.tropecos,
    required this.estrelas,
    required this.pontos,
  });
}
