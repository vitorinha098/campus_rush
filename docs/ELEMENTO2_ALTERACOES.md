# Elemento 2 – Revisão e alterações (4/12/2026)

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
| `ecras/ecra_jogo_contentor.dart` | Lê `config/jogo` do Firestore antes de criar o jogo, com valores por defeito se não houver rede | B8, RC9 |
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
- **Elemento 3**: os parâmetros ficam em `config/jogo`
  (`initialLives`, `baseSpeed`, `spawnRate`). Remover uma pontuação suspeita =
  apagar `leaderboard/{uid}` (e as entradas em `scores`). Acrescentar as regras
  das coleções do "O Meu Campus" no fim do `firestore.rules`.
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
