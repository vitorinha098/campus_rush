# Elemento 2 – Revisão e alterações

## 00000. Loja "O Meu Campus" (11/12/2026)

- `modelos/melhorias_modelo.dart`: 4 edifícios × 3 níveis (preços 20/50/100 ECTS)
  e os efeitos na corrida (Biblioteca +3 s, Ginásio recupera mais depressa,
  Residência começa 15 m à frente, Cafetaria +5% de créditos dourados).
- `ecras/ecra_campus.dart` (rota `/campus`, botão no Menu): saldo e compras.
- `PontuacaoServico.comprarMelhoria`: transação do Firestore (o saldo nunca
  fica negativo); `progresso/{uid}.melhorias`; limites nas Security Rules.
- O jogo recebe as melhorias no início de cada corrida.
- +3 testes unitários.

## 0000. Integração da parte do Elemento 1 (11/12/2026)

- Entram: `providers/` (Auth, Audio, Theme), `servicos/auth_servico.dart`,
  `ecras/auth/`, `ecras/menu/`, `utils/validadores.dart`, `utils/dialogos.dart`
  e os 5 testes de widget (`test/ecra_login_test.dart`, `test/ecra_menu_test.dart`).
- `rotas.dart`: o `redirect` da Elemento 1 (sessão + perfil) junto com todas
  as rotas reais. `appRouter` continua global para as notificações.
- `main.dart`: `MultiProvider` + notificações + anúncios + tema.
- **Tema**: o `app_theme.dart` (Material azul) foi trocado pelo `temaPixel()`, que
  agora tem versão clara e escura; o `ThemeProvider` escolhe entre elas. O
  ecrã de jogo usa sempre o tema escuro.
- **Áudio**: o `AudioProvider` (música e efeitos separados, nas Definições)
  passou a controlar o `AudioJogo`; o botão de som do HUD usa o mesmo provider.
- O jogo provisório da Elemento 1 (`ecras/jogo/`, `jogo/componentes/pista.dart`,
  `controlos_toque.dart`, o seu `estudante.dart` e `hud_overlay.dart`) não
  entrou: o motor do jogo é o do Elemento 2.
- Saiu o login de teste temporário (`ecras/dev/`).

## 000. Integração da parte do Elemento 3 (10/12/2026)

O Elemento 3 partiu da versão do jogo de 17/11 (endless runner com vidas).
O que ele fez foi integrado no jogo atual ("Corrida para a Aula"):

| Do Elemento 3 | Como ficou |
|---|---|
| Painel de admin (dashboard com 4 indicadores, contas, bloquear, mudar perfil) | Igual (`lib/ecras/admin/`) |
| Gestão do jogo: configuração remota `game_config/current` | Igual, mas "vidas iniciais" passou a "segundos extra em todos os níveis" (`tempoExtra`), porque já não há vidas. O jogo lê este documento (deixou de existir `config/jogo` e o `configuracao_servico.dart`) |
| Remover pontuações suspeitas / apagar recordes | Atua na `leaderboard` e nos recordes por nível do `progresso` (se só apagasse `scores`, o total voltava na corrida seguinte) |
| Anúncios do admin (aviso na app + ecrã `/anuncios`) | Igual, e cada anúncio também cria um pedido de **push broadcast** para o servidor de notificações (RC6 b) |
| Áudio (`audio_jogo.dart`, música e 3 efeitos, som on/off guardado) | Ligado ao novo motor: música durante a corrida, som ao tropeçar, ao apanhar ECTS e ao chegar atrasado; botão de som no HUD |
| Sprites: livros, cadeira, créditos (verde e dourado), impacto | Livros = obstáculo "sebentas"; cadeira = obstáculo novo (níveis 3–5); crédito dourado = vale 5 ECTS (10% das moedas); impacto = efeito ao tropeçar. Substituem a moeda e as sebentas do Elemento 2 |
| Bloqueio da conta antes de jogar | Igual, no `ecra_jogo_contentor.dart` |
| Security Rules | Juntas com as do Elemento 2 num só `firestore.rules` |
| Ecrã "Sobre" | Reescrito para os níveis novos, com os créditos de todos os assets (B10) |
| 2 testes unitários | Adaptados (validadores com `tempoExtra`; o teste do gerador antigo saiu) |
| Obstáculos/colecionáveis/gerador/hitbox antigos | Não usados (o motor novo já tem os seus); continuam no histórico do Git |

---

## 00. Visual em pixel art (6/12/2026, 3.ª ronda)

- **Sprites animados (B5)** em `assets/images/`, desenhados pixel a pixel pelo
  script `ferramentas/gerar_sprites.py` (Python + Pillow). Para mudar uma
  cor ou um desenho: editar o script e correr `python ferramentas/gerar_sprites.py`.
  - `estudante.png`: 6 frames (4 a correr, salto, tropeção) →
    `SpriteAnimationGroupComponent` com 3 estados.
  - `colega.png` (2 frames a andar), `moeda.png` (4 frames a girar),
    `poca.png`, `sebentas.png`, `sinal.png`, `carrinho.png`, `porta.png`.
  - `chao_1..5.png` e `berma_1..5.png`: chão e laterais de cada nível
    (calçada portuguesa e relva; linóleo e cacifos; alcatifa e cadeiras;
    parquet e estantes; sala de exames e mesas).
- **Tema da app** (`lib/tema.dart`): paleta `CoresPixel`, letras pixel
  (`PressStart2P` nos títulos, `PixelifySans` no texto), cantos retos e
  contornos. Aplicado no `MaterialApp` (`theme: temaPixel()`), por isso os
  ecrãs dos colegas também ficam com este aspeto.
- `pubspec.yaml`: secções `assets:` e `fonts:` novas.

### Créditos dos assets (B10) – copiar para o README e para o ecrã "Sobre"

| Asset | Autor | Licença |
|---|---|---|
| Sprites e cenários (`assets/images/`) | Criados pelo grupo com o script `ferramentas/gerar_sprites.py` (gerado com apoio de IA – Claude) | Próprios |
| Paleta de cores "Sweetie 16" | GrafxKid (lospec.com/palette-list/sweetie-16) | Uso livre |
| Letra "Press Start 2P" | CodeMan38 | SIL Open Font License 1.1 (`assets/fonts/OFL-PressStart2P.txt`) |
| Letra "Pixelify Sans" | Stefie Justprince | SIL Open Font License 1.1 (`assets/fonts/OFL-PixelifySans.txt`) |

---

## 0. Novo design: "Corrida para a Aula" (4/12/2026, 2.ª ronda)

O jogo deixou de ser um endless runner com vidas. Agora:

- **5 níveis** (`lib/jogo/niveis.dart`): Pátio, Corredores, Anfiteatro,
  Biblioteca e Dia de Exames. Cada um tem uma aula de destino, um tempo
  limite e uma distância até à sala. A cada nível há mais velocidade, mais
  obstáculos e tipos novos (B4).
- **Contra o relógio**: chegar à sala antes de o tempo acabar = vitória com
  1–3 estrelas; o tempo acaba = "Chegaste atrasado! Falta marcada."
- **Tropeçar** abranda para 30% da velocidade e recupera em 2 s (sem vidas).
- **Salto** (swipe para cima / seta cima / espaço): passa por cima de poças e
  sebentas; sinais, colegas e carrinhos só se evitam mudando de faixa.
- **Colega distraído**: obstáculo que muda de faixa sozinho (níveis 3–5).
- **HUD em overlay Flutter** (`hud_overlay.dart`): relógio (vermelho nos
  últimos 10 s), barra de distância, moedas, aviso de tropeção.
- **Seleção de níveis** (`ecra_niveis.dart`, rota `/niveis`): níveis
  desbloqueiam-se um a um; mostra estrelas, melhor resultado e saldo ECTS.
- **Progresso no Firestore** (`progresso/{uid}`, B7): nível desbloqueado,
  estrelas e melhor pontuação por nível, saldo `moedasEcts` (para a loja do
  Elemento 3).
- **Leaderboard** = soma do melhor resultado de cada nível.
- **Pontos** de uma vitória = 100 × n.º do nível + 10 × segundos que sobraram
  + 15 × moedas.
- `game_config/current` passa a ter `baseSpeed`, `spawnRate` e `tempoExtra`
  (já não há `initialLives`).
- **Login de teste temporário** (`ecras/dev/ecra_login_teste.dart`, rota
  `/login-teste`): sem sessão iniciada a pontuação não era gravada. Apagar
  depois do merge com o login do Elemento 1.

### Ficheiros (2.ª ronda)
- Novos: `lib/jogo/niveis.dart`, `lib/jogo/componentes/` (estudante,
  obstáculo, moeda, cenário – antes estavam todos no ficheiro do jogo),
  `lib/jogo/overlays/hud_overlay.dart`, `lib/modelos/progresso_modelo.dart`,
  `lib/ecras/ecra_niveis.dart`, `lib/ecras/dev/ecra_login_teste.dart`.
- Reescritos: `campus_rush_game.dart`, `fim_de_jogo_overlay.dart`,
  `ecra_jogo_contentor.dart`, `pontuacao_servico.dart`, `configuracao_jogo_modelo.dart`,
  `pontuacao_modelo.dart`, os dois ficheiros de `test/`.
- Alterados: `rotas.dart`, `pausa_overlay.dart`, `ecra_leaderboard.dart`,
  `ecra_perfil.dart`, `configuracao_servico.dart`, `firestore.rules`.

### Testes (RC11)
`flutter test` → 12 testes unitários + 2 testes de widget.

---

## Histórico: 1.ª ronda (revisão inicial)


## 1. Antes de testar: configurar o Firebase para Android

O `lib/firebase_options.dart` só tem a configuração **Web** (`appId ...:web:...`).
O Android é obrigatório no enunciado, e as notificações push não funcionam sem
uma app Android registada no Firebase. Na raiz do projeto:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=projetopm   # escolher android (e web)
```

Isto regenera o `firebase_options.dart` com as plataformas certas.
Não é preciso mudar mais nada no código.

## 2. O que mudou

| Ficheiro | Alteração | Requisito |
|---|---|---|
| `jogo/campus_rush_game.dart` | Colisões passam a usar o sistema do Flame (`HasCollisionDetection` + hitboxes) em vez de comparar distâncias à mão | B5 |
| | `_jogadorSkin` deixou de ser `late`: o teste 3 rebentava com `LateInitializationError` | RC11 |
| | Não é possível pausar depois do fim de jogo | B3 |
| | `spawnRate` da configuração é usado (o admin passa a controlá-lo) | B8 |
| | Pontuação visível no topo durante a corrida | B5 (HUD) |
| `ecras/ecra_jogo_contentor.dart` | Lê `game_config/current` do Firestore antes de criar o jogo, com valores por defeito se não houver rede | B8, RC9 |
| | Removido o botão de teste "Simular Colisão" | — |
| | O aviso "NOVO RECORDE" já não passa para a partida seguinte | B3 |
| | Erro ao gravar sem rede mostra mensagem | RC9 |
| `servicos/pontuacao_servico.dart` | Nova coleção `leaderboard/{uid}` com a melhor pontuação de cada jogador: o Top 10 tem 10 jogadores diferentes | B7 |
| | Posição própria com `count()` (antes lia a coleção inteira) | B7 |
| | Quem é ultrapassado recebe um pedido de notificação | B9, RC6a |
| `ecras/ecra_leaderboard.dart` | (era `cra_leaderboard.dart`) Posição atualiza em tempo real; pull-to-refresh; estados de erro/vazio | RC5, RC9 |
| `servicos/notificacoes_servico.dart` | Guarda o token FCM em `users/{uid}`; SnackBar com a app aberta; ao tocar na notificação abre o ecrã do campo `rota` | RC6 |
| `ecras/ecra_perfil.dart` | Editar nome (com validação); `set(merge)` em vez de `update`; erro no histórico | RC9 |
| `servidor_notificacoes/` | Servidor Node que envia as pushes (Spark não tem Cloud Functions) | RC6 |
| `firestore.rules` | Regras de segurança | RC3 |
| `test/elemento2_extra_test.dart` | +3 testes unitários e 2 testes de widget | RC11 |

## 3. Correr o servidor de notificações

1. Firebase Console → ⚙️ Definições do projeto → Contas de serviço →
   **Gerar nova chave privada**. Guardar como
   `servidor_notificacoes/service-account.json` (já está no `.gitignore`;
   **nunca** fazer commit deste ficheiro).
2. `cd servidor_notificacoes && npm install && npm start`
3. Tem de estar a correr no portátil durante a demo.

Pedido que o painel de admin (Elemento 3) deve criar para avisar todos:

```dart
FirebaseFirestore.instance.collection('pedidos_notificacao').add({
  'tipo': 'broadcast',            // ou 'grupo' com 'role': 'player'
  'titulo': 'Novo desafio!',
  'corpo': 'Faz 1000 pts até domingo.',
  'rota': '/leaderboard',
  'estado': 'pendente',
  'criadoPor': uidDoAdmin,
  'criadoEm': FieldValue.serverTimestamp(),
});
```

## 4. Combinar com os colegas

- **Elemento 1**: o registo tem de criar `users/{uid}` com `role: 'player'` e
  `isBlocked: false` (as regras recusam outra coisa). Manter
  `scaffoldMessengerKey` no `MaterialApp` do `main.dart`.
- **Elemento 3**: os parâmetros ficam em `game_config/current`
  (`baseSpeed`, `spawnRate`, `tempoExtra`). Remover uma pontuação suspeita =
  apagar `leaderboard/{uid}` (e as entradas em `scores`). O saldo de moedas
  para a loja está em `progresso/{uid}.moedasEcts` (gastar com
  `FieldValue.increment(-preco)`). Proposta: cada edifício dá uma melhoria
  na corrida (Cafetaria → café dura mais; Ginásio → recupera mais depressa
  do tropeção; Biblioteca → +5 s por nível; Residência → começa mais perto).
  Acrescentar as regras das coleções do "O Meu Campus" no fim do
  `firestore.rules`.
- O histórico do perfil precisa de um índice composto (`userId` + `timestamp`).
  Na primeira execução aparece um erro na consola com um link: abrir e criar.

## 5. Ainda falta na parte do Elemento 2

- **Sprites animados (B5)**: o estudante, os obstáculos e as moedas são desenhados
  com formas. É preciso uma spritesheet (`SpriteAnimationComponent`).
- **Câmara/mundo maior que o ecrã (B5)**: justificar no README ou acrescentar um
  fundo com parallax.
- **Créditos dos assets (B10)** no README e no ecrã "Sobre".

## 6. Registo de utilização de IA (copiar para o documento do grupo)

| Ferramenta | Para quê | Onde |
|---|---|---|
| Gemini | Geração inicial do motor do jogo, overlays, perfil, leaderboard e testes | `lib/jogo/`, `lib/ecras/`, `lib/servicos/`, `test/` |
| Claude | Revisão do código face ao enunciado; correção de bugs; colisões Flame; leaderboard por jogador; notificações (cliente e servidor); regras do Firestore; testes extra | ficheiros da tabela da secção 2 |
| Claude | Integração da parte do Elemento 3 no jogo novo (admin, anúncios + push, áudio, sprites, regras, testes) | ver secção 000 |
| Claude | Sprites em pixel art (script gerador), tema visual da app e integração dos sprites animados no Flame | `ferramentas/`, `assets/`, `lib/tema.dart`, `lib/jogo/componentes/` |
| Claude | Redesenho para "Corrida para a Aula" (níveis, relógio, tropeção, salto, HUD, seleção de níveis, progresso) a partir das ideias do grupo e do docente | ficheiros da secção 0 |
