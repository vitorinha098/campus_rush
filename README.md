# 🏃 Campus Rush — Corrida para a Aula

Projeto da UC **Programação para Mobilidade (PROGMOB) 2026** — Vertente B (Jogo).
Flutter + Flame + Firebase.

---

## 1. O tema

Estás atrasado para a aula! Em cada nível, o estudante tem de atravessar o campus e **chegar à porta da sala antes de o tempo acabar**. Se o relógio chegar a zero: *"Chegaste atrasado! Falta marcada."*

- **5 níveis** (Pátio, Corredores, Anfiteatro, Biblioteca, Dia de Exames). Em cada nível há mais velocidade, mais obstáculos e tipos novos.
- **Tropeçar** num obstáculo abranda o estudante para 30% da velocidade, e ele recupera aos poucos. Não há vidas: o castigo é perder tempo.
- **Saltar** passa por cima de poças e pilhas de livros. Sinais, cadeiras, carrinhos e colegas distraídos só se evitam mudando de faixa.
- **Créditos ECTS:** os verdes valem 1 e os dourados (raros) valem 5. Dão pontos e acumulam num saldo.
- **Loja "O Meu Campus":** o saldo de ECTS compra melhorias em 4 edifícios, com 3 níveis cada: 📚 Biblioteca (+3 s por nível), 👟 Ginásio (recuperação mais rápida), 🏠 Residência (começa 15 m mais perto) e ☕ Cafetaria (mais créditos dourados).
- **1 a 3 estrelas** por nível, conforme o tempo que sobra. Os níveis desbloqueiam-se um a um.
- **Leaderboard global** com a soma do melhor resultado de cada nível.
- **Administração:** indicadores, gestão de contas, parâmetros do jogo remotos, remoção de pontuações suspeitas e anúncios com notificação push.

### Equipa

| Elemento | Responsabilidades |
|---|---|
| Elemento 1 — Leonor Bento | Autenticação (login, registo, recuperação de password, logout, expulsão de contas bloqueadas), Menu principal, Definições (tema claro/escuro/sistema, música, efeitos), proteção de rotas, Providers |
| Elemento 2 — Vitória Pinto | Motor do jogo (níveis, colisões, salto, HUD, overlays), sprites e cenários, tema visual, Perfil, Leaderboard, progresso, notificações push (app + servidor) |
| Elemento 3 — Luís ⚠️ *(apelido)* | Painel de administração (indicadores, contas, parâmetros do jogo, pontuações suspeitas, anúncios), áudio, sprites dos créditos/livros/cadeira/impacto, ecrã Sobre, Security Rules |

---

## 2. Screenshots

As imagens estão em `docs/screenshots/`.

| Escolha de nível | Fim de corrida | Loja "O Meu Campus" |
|---|---|---|
| ![Níveis](docs/screenshots/niveis.png) | ![Fim de corrida](docs/screenshots/fim.png) | ![Loja](docs/screenshots/loja.png) |

| Leaderboard | Admin — Dashboard e contas | Admin — Gestão do jogo |
|---|---|---|
| ![Leaderboard](docs/screenshots/leaderboard.png) | ![Admin dashboard](docs/screenshots/admin_dashboard.png) | ![Admin jogo](docs/screenshots/admin_jogo.png) |

---

## 3. Instalação e configuração

### 3.1 Requisitos
- Flutter **3.47** (stable) e Dart **3.13**
- Node.js **18+** (só para o servidor de notificações)
- Um projeto Firebase no plano **Spark** (gratuito)

### 3.2 Correr a app
```bash
git clone https://github.com/vitorinha098/campus_rush.git
cd campus_rush
flutter pub get
flutter run            # Android (emulador ou telemóvel)
flutter run -d chrome  # Web
```

### 3.3 Configurar o Firebase (para usar um projeto Firebase próprio)
1. Criar um projeto em <https://console.firebase.google.com>.
2. **Authentication → Sign-in method →** ativar **Email/Password**.
3. **Firestore Database →** criar a base de dados.
4. Ligar a app ao projeto. Isto gera o `lib/firebase_options.dart`. É preciso ter a Firebase CLI instalada e a sessão iniciada:
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure --project=<id-do-projeto>
   # escolher as plataformas android e web
   ```
5. Publicar as regras de segurança:
   ```bash
   firebase deploy --only firestore:rules
   ```
   Em alternativa: Consola → Firestore → Regras → colar `firestore.rules` → Publicar.
6. O histórico do perfil precisa de um **índice composto** (`scores`: `userId` ↑ + `timestamp` ↓). Na primeira execução, o erro na consola de debug mostra um link que o cria automaticamente.
7. Criar o primeiro administrador: depois de registar a conta, mudar à mão o campo `role` do documento `users/{uid}` para `"admin"`.

### 3.4 Servidor de notificações push
No plano Spark não há Cloud Functions, e a app não pode enviar pushes diretamente: precisaria da chave da conta de serviço, que é secreta (RC12). Por isso, as pushes são enviadas por um pequeno servidor Node.js:

1. Consola Firebase → ⚙️ Definições do projeto → **Contas de serviço** → **Gerar nova chave privada**.
2. Guardar o ficheiro como `servidor_notificacoes/service-account.json`. Este ficheiro está no `.gitignore` e **nunca** deve ir para o repositório.
3. Correr:
   ```bash
   cd servidor_notificacoes
   npm install
   npm start
   ```

O servidor fica à escuta da coleção `pedidos_notificacao` e envia cada pedido por FCM.

### 3.5 APK de release
```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```
O build precisa do **NDK 28.2.13676358**. Se o Gradle não o conseguir instalar sozinho: Android Studio → Settings → Android SDK → SDK Tools → *Show Package Details* → NDK (Side by side) → 28.2.13676358.

O projeto não tem suporte para desktop: corre num emulador ou telemóvel Android, ou com `-d chrome`.

---

## 4. Contas de teste

| Perfil | Email | Password | Dados de exemplo |
|---|---|---|---|
| Jogador | `jogador@campusrush.pt` | `Jogador098` | Níveis 1–3 concluídos, na leaderboard, saldo ECTS e melhorias compradas na loja |
| Administrador | `admin@campusrush.pt` | `Admin098` | Acesso ao painel (Menu → Administração; ⚙️ → Gestão do jogo); anúncio "Bem-vindos ao Campus Rush!" enviado |

Para criar outro administrador: com a conta de admin, abrir *Administração* e carregar no escudo ao lado da conta. Em alternativa, mudar o campo `role` para `"admin"` em `users/{uid}`, na consola do Firebase.

---

## 5. Arquitetura

A app está organizada em camadas, com a interface separada da lógica e dos dados:

```
lib/
├── main.dart                  # Arranque: Firebase, notificações, Providers, tema, router
├── rotas.dart                 # go_router: rotas + redirect por sessão e por perfil
├── providers/                 # ESTADO — AuthProvider, AudioProvider, ThemeProvider
├── tema.dart                  # Tema pixel art (paleta CoresPixel, letras, botões)
├── modelos/                   # DADOS — classes simples com toMap/fromMap
│   ├── utilizador_modelo.dart
│   ├── pontuacao_modelo.dart
│   ├── progresso_modelo.dart
│   ├── melhorias_modelo.dart  # edifícios da loja, preços e efeitos
│   ├── configuracao_jogo_modelo.dart
│   └── anuncio_modelo.dart
├── servicos/                  # ACESSO AO BACKEND — Firestore e FCM
│   ├── pontuacao_servico.dart     # resultados, progresso, leaderboard, pedidos de push
│   ├── config_servico.dart        # game_config, pontuações suspeitas, anúncios
│   ├── auth_servico.dart          # Firebase Auth + criação do perfil no registo
│   ├── utilizador_servico.dart    # contas e indicadores do admin
│   └── notificacoes_servico.dart  # token FCM, abrir notificação → ecrã certo
├── utils/                     # LÓGICA PURA — testável sem Firebase
│   ├── regras_admin.dart      # validadores dos parâmetros e permissões de admin
│   ├── validadores.dart       # validadores dos formulários de autenticação
│   └── dialogos.dart          # confirmação de terminar sessão
├── ecras/                     # INTERFACE — ecrãs Flutter
│   ├── auth/                  # ecra_login, ecra_registo, ecra_recuperar_password
│   ├── menu/                  # ecra_menu, ecra_definicoes
│   ├── ecra_niveis.dart, ecra_jogo_contentor.dart, ecra_leaderboard.dart,
│   │   ecra_perfil.dart, ecra_campus.dart (loja), ecra_anuncios.dart, ecra_sobre.dart
│   └── admin/                 # ecra_admin_dashboard, ecra_admin_jogo, guarda_admin
├── widgets/
│   └── ouvinte_anuncios.dart  # Mostra os anúncios do admin em qualquer ecrã
└── jogo/                      # MOTOR DO JOGO (Flame)
    ├── campus_rush_game.dart  # FlameGame: relógio, distância, tropeção, salto, input
    ├── niveis.dart            # Definição dos 5 níveis, estrelas e pontos
    ├── audio_jogo.dart        # Música e efeitos (flame_audio)
    ├── componentes/           # estudante, obstáculo, moeda ECTS, cenário, impacto
    └── overlays/              # HUD, pausa, fim de corrida (widgets Flutter)

servidor_notificacoes/         # Servidor Node.js (firebase-admin) que envia as pushes
ferramentas/gerar_sprites.py   # Script que gera os sprites pixel art do Elemento 2
assets/images, audio, fonts    # Recursos gráficos, sons e letras
firestore.rules                # Regras de segurança do Firestore (RC3)
test/                          # Testes unitários e de widget
```

### 5.1 Dados no Firestore

| Coleção | Conteúdo | Quem escreve |
|---|---|---|
| `users/{uid}` | email, username, `role` (`player`/`admin`), `isBlocked`, foto (base64), `fcmToken` | o próprio (exceto `role`/`isBlocked`); o admin altera `role`/`isBlocked` de outros |
| `scores/{id}` | histórico de cada corrida | o próprio jogador; o admin apaga |
| `progresso/{uid}` | nível desbloqueado, estrelas e melhor resultado por nível, saldo `moedasEcts`, `melhorias` da loja (0–3 por edifício) | o próprio (compras numa transação); o admin limpa os recordes |
| `leaderboard/{uid}` | total do jogador (soma do melhor de cada nível) | o próprio, só se o total subir; o admin apaga |
| `game_config/current` | `baseSpeed`, `spawnRate`, `tempoExtra` | só o admin, com limites validados nas regras |
| `anuncios/{id}` | anúncios do admin | só o admin |
| `pedidos_notificacao/{id}` | pedidos lidos pelo servidor de notificações | o admin (broadcast/grupo); o jogador ("foste ultrapassado") |

### 5.2 Gestão de estado (RC8)

A abordagem escolhida é o **Provider** (`ChangeNotifier` + `MultiProvider` em `main.dart`):

| Provider | Estado | Usado por |
|---|---|---|
| `AuthProvider` | sessão (uid), perfil do Firestore em tempo real (`role`, `isBlocked`), login/registo/logout/recuperação com mensagens de erro em português | `redirect` do go_router (`refreshListenable`), Menu, Login, Registo |
| `AudioProvider` | música e efeitos ligados/desligados (guardados com `shared_preferences`) | Definições, botão de som do HUD, motor de áudio do jogo |
| `ThemeProvider` | tema claro / escuro / do sistema (guardado) | `MaterialApp` (`themeMode`), Definições |

O `AuthServico` (Firebase) é injetado no `AuthProvider` através do `Provider`, o que permite trocá-lo por um serviço falso nos testes de widget (`test/helpers/auth_teste.dart`).

**Justificação:** o Provider é a abordagem recomendada na documentação do Flutter para apps desta dimensão. É simples de explicar e de testar, e chega para o estado global que temos (sessão, preferências). Os dados do Firestore que mudam em tempo real (leaderboard, progresso, anúncios) são consumidos diretamente como `Stream`s com `StreamBuilder`, porque o Firestore já é reativo. O estado do jogo fica dentro do `CampusRushGame`, e o HUD é atualizado por um `ValueNotifier`, para não reconstruir o jogo.

### 5.3 Notificações push (RC6, B9)
1. **Automática:** quando um jogador sobe na leaderboard, a app cria um pedido `recorde_ultrapassado` para cada jogador ultrapassado (máx. 5). Estes recebem *"Foste ultrapassado! 🏃"*, e a notificação abre a **Leaderboard**.
2. **Do administrador:** cada anúncio enviado em *Admin → Gestão de Jogo* cria um pedido `broadcast` para o tópico `anuncios_globais`, que chega a **todos** os jogadores. A notificação abre o ecrã **Anúncios**. O servidor também suporta o tipo `grupo` (todos os utilizadores com um dado `role`).
3. A app guarda o token FCM em `users/{uid}.fcmToken`. Com a app aberta, mostra um SnackBar. Ao tocar numa notificação (app em segundo plano ou fechada), navega para a rota indicada no campo `rota`.

---

## 6. Packages usados

| Package | Para quê |
|---|---|
| `flame` | Motor de jogo 2D (componentes, sprites animados, colisões, input) |
| `flame_audio` | Música de fundo e efeitos sonoros |
| `firebase_core`, `firebase_auth` | Ligação ao Firebase e autenticação |
| `cloud_firestore` | Base de dados remota em tempo real |
| `firebase_messaging` | Notificações push (FCM) |
| `go_router` | Navegação declarativa |
| `provider` | Gestão de estado: sessão, áudio e tema (RC8) |
| `image_picker` | Câmara e galeria para a foto de perfil (recurso nativo) |
| `shared_preferences` | Preferências de som e de tema, e último anúncio visto, guardadas no dispositivo |
| `flutter_lints`, `flutter_test` | Análise estática e testes |
| `firebase-admin` (Node.js) | Envio das notificações no servidor |

---

## 7. Cumprimento dos requisitos

### Requisitos comuns

| ID | Requisito | Onde está implementado |
|---|---|---|
| RC1 | Autenticação | `ecras/auth/` (login, registo, recuperação de password), logout no Menu e nas Definições (`utils/dialogos.dart`, com confirmação); `servicos/auth_servico.dart` (Firebase Auth); contas bloqueadas são expulsas (`providers/auth_provider.dart`) |
| RC2 | Perfis | `role` em `users/{uid}`: **Jogador** (jogo, perfil, leaderboard) e **Administrador** (+ `/admin/dashboard`, `/admin/jogo`). `ecras/admin/guarda_admin.dart` |
| RC3 | Permissões no servidor | `firestore.rules`: só o admin altera `role`/`isBlocked`/`game_config`/anúncios; pontuações validadas (só as próprias, valores limitados, o total só sobe); contas bloqueadas não gravam |
| RC4 | Painel de administração | `ecras/admin/ecra_admin_dashboard.dart`: 4 indicadores (utilizadores, registos nos últimos 7 dias, partidas, contas bloqueadas), lista de contas, mudar perfil, bloquear/desbloquear. `ecra_admin_jogo.dart`: gerir conteúdo (anúncios, parâmetros, pontuações) |
| RC5 | Dados remotos em tempo real | `ecras/ecra_leaderboard.dart` (stream em tempo real + pull-to-refresh), `ecras/ecra_niveis.dart` (progresso em tempo real), `widgets/ouvinte_anuncios.dart` |
| RC6 | Notificações push | (a) automática "foste ultrapassado": `servicos/pontuacao_servico.dart`; (b) do admin: `servicos/config_servico.dart` → `enviarAnuncio`; envio em `servidor_notificacoes/index.js`; abrir → ecrã certo: `servicos/notificacoes_servico.dart` |
| RC7 | Navegação | `rotas.dart` (go_router): `redirect` envia para `/login` sem sessão, e de `/admin/*` para `/menu` se não for admin, reavaliado sempre que o `AuthProvider` muda; segunda proteção em `ecras/admin/guarda_admin.dart` |
| RC8 | Gestão de estado | **Provider** (`providers/`), justificado na secção 5.2 |
| RC9 | Robustez | Formulários validados (login, registo, recuperação, editar nome, parâmetros do admin, anúncios); erros do Firebase traduzidos (ex.: "Sem ligação à internet."); estados de carregamento, vazio e erro em todas as listas; sem rede: a configuração usa valores por defeito, mostra-se uma mensagem ao gravar resultados e a leaderboard mantém o último estado |
| RC10 | Recurso nativo | Câmara/galeria para a foto de perfil: `ecras/ecra_perfil.dart` (`image_picker`) |
| RC11 | Testes | **17 testes unitários + 7 de widget** em `test/` (ver secção 9) |
| RC12 | Repositório | Cada elemento trabalhou no seu branch (`feature/elemento-1`, `-2`, `-3`). As três partes foram juntas no branch `integracao` e depois na `main`. Segredos fora do repositório (`.gitignore`: `service-account*.json`) |

### Vertente B — Jogo

| ID | Requisito | Onde está implementado |
|---|---|---|
| B1 | 8 ecrãs fora do jogo | **13 ecrãs:** Login, Registo, Recuperar password, Menu, Definições, Perfil, Leaderboard, Níveis, O Meu Campus, Anúncios, Sobre, Admin Dashboard e Admin Jogo (+ ecrã do jogo) |
| B2 | Perfis | Administrador + Jogador |
| B3 | Ciclo de jogo | Menu → Níveis → Jogo → Pausa (`pausa_overlay.dart`) → Fim (`fim_de_jogo_overlay.dart`, com pontos e estrelas) → Repetir / Próximo nível, sem sair da app |
| B4 | Conteúdo | **5 níveis** em `jogo/niveis.dart`, cada um mais rápido, com mais obstáculos e tipos novos |
| B5 | Mecânicas Flame | **Sprites animados:** estudante (correr/saltar/tropeçar), colega, créditos, impacto. **Colisões:** `HasCollisionDetection` + hitboxes. **Input tátil:** toque, swipe e salto. **Overlays:** HUD, pausa, fim. **Câmara:** ver justificação abaixo |
| B6 | Áudio | `jogo/audio_jogo.dart`: música e 3 efeitos. Interruptores de **música** e **efeitos** em **Definições** (`ecras/menu/ecra_definicoes.dart`), guardados pelo `AudioProvider`; botão de som rápido no HUD |
| B7 | Dados no backend | `progresso/{uid}` (níveis, estrelas, melhores resultados, ECTS); leaderboard com **top 10 + posição do próprio jogador** (`count()`) |
| B8 | Administração do jogo | Remover pontuações suspeitas e apagar todos os recordes; **3 parâmetros remotos** (`baseSpeed`, `spawnRate`, `tempoExtra`) em `game_config/current`, lidos no início de cada corrida |
| B9 | Notificações específicas | *"Foste ultrapassado!"* quando alguém bate o teu total |
| B10 | Recursos gráficos | Assets próprios ou com licença livre. Créditos na secção 8 e no ecrã **Sobre** |

### Valorizações (secção 6)
- **Modo claro/escuro e tema do sistema:** Definições → Aspeto (`ThemeProvider`, `tema.dart`).
- **Painel de administração em Flutter Web:** funciona com `flutter run -d chrome`.
- **Economia de jogo:** loja "O Meu Campus" (`ecras/ecra_campus.dart`, `modelos/melhorias_modelo.dart`), com compras numa transação do Firestore e limites validados nas Security Rules.

**Justificação da câmara (B5):** o Campus Rush é um *runner* vertical de 3 faixas, e a ação cabe sempre no ecrã. Em vez de mover uma câmara sobre um mundo maior, é o mundo que se move na direção do estudante: o chão, as bermas, os obstáculos e a porta da sala descem à velocidade do jogo. O efeito é equivalente a percorrer um mundo de 450–1100 m (a distância de cada nível), e o jogador fica sempre na mesma posição vertical, o que é o habitual neste género de jogo.

---

## 8. Créditos e código de terceiros (B10)

| Recurso | Autor / origem | Licença |
|---|---|---|
| Sprites do estudante, colega, poça, sinal, carrinho, porta e cenários | Grupo (Elemento 2), gerados por `ferramentas/gerar_sprites.py` | Próprios |
| Sprites dos livros, cadeira, créditos ECTS e impacto | Grupo (Elemento 3) | Próprios |
| Música e efeitos sonoros (`assets/audio/`) | Grupo (Elemento 3) | Próprios |
| Paleta "Sweetie 16" | GrafxKid — lospec.com/palette-list/sweetie-16 | Uso livre |
| Letra "Press Start 2P" | CodeMan38 | SIL OFL 1.1 (`assets/fonts/OFL-PressStart2P.txt`) |
| Letra "Pixelify Sans" | Stefie Justprince | SIL OFL 1.1 (`assets/fonts/OFL-PixelifySans.txt`) |

**Código adaptado** (também identificado com um comentário nos ficheiros):
- `jogo/componentes/impacto.dart`, `jogo/componentes/moeda_ects.dart` e `jogo/audio_jogo.dart`: adaptados do exemplo **"Chuva de Meteoros"** (Aula 8, Moodle PROGMOB).

---

## 9. Testes

```bash
flutter analyze   # No issues found!
flutter test      # 24 testes
```

| Ficheiro | Tipo | O que testa |
|---|---|---|
| `test/pontuacao_e_progressao_test.dart` | 8 unitários | Conversão dos modelos, configuração por defeito, soma do progresso, regras e efeitos da loja, estrelas, dificuldade crescente dos níveis, validação do nome |
| `test/elemento2_extra_test.dart` | 7 unitários | Relógio e distância, melhorias da loja aplicadas à corrida, tropeção e recuperação, proteção após tropeçar, salto, derrota por tempo, vitória com estrelas e pontos |
| `test/elemento2_extra_test.dart` | 2 de widget | Ecrã de fim de corrida (vitória e derrota) |
| `test/ecra_login_test.dart` | 2 de widget | Validação dos campos sem chamar o Firebase; credenciais erradas → mensagem em português, e-mail limpo de espaços |
| `test/ecra_menu_test.dart` | 3 de widget | Jogador não vê o botão de admin; admin vê; terminar sessão pede confirmação |
| `test/configuracao_e_permissoes_admin_test.dart` | 2 unitários | Validadores dos parâmetros, configuração inválida → por defeito, permissões de admin, indicador de registos recentes |

---

## 10. Utilização de IA

A IA foi usada como apoio. Todo o código foi revisto, testado e compreendido pelo grupo, e cada elemento sabe explicar a sua parte.

| Elemento | Ferramenta | Para quê | Onde |
|---|---|---|---|
| Elemento 2 | Gemini | Primeira versão do motor do jogo, overlays, perfil, leaderboard e testes | `lib/jogo/`, `lib/ecras/`, `lib/servicos/`, `test/` (versão inicial) |
| Elemento 2 | Claude (Anthropic) | Revisão face ao enunciado e correção de bugs; colisões Flame; leaderboard por jogador; notificações (app + servidor Node); Security Rules; redesenho para níveis contra o relógio; script de sprites pixel art e tema visual (claro/escuro); integração das partes dos Elementos 1 e 3 (rotas, áudio, tema); testes; este README | `lib/jogo/`, `lib/servicos/`, `lib/ecras/`, `lib/tema.dart`, `servidor_notificacoes/`, `ferramentas/`, `firestore.rules`, `test/`, `README.md` |
| Elemento 3 | ⚠️ Claude Code *(confirmar com o Luís)* | ⚠️ Painel de administração, áudio, sprites, Security Rules, testes | `lib/ecras/admin/`, `lib/servicos/config_servico.dart`, `lib/utils/`, `lib/jogo/audio_jogo.dart` |
| Elemento 1 | ⚠️ *(confirmar com a Leonor)* | ⚠️ | `lib/ecras/auth/`, `lib/ecras/menu/`, `lib/providers/`, `lib/servicos/auth_servico.dart`, `test/ecra_*_test.dart` |

O registo detalhado das alterações do Elemento 2 está em `docs/ELEMENTO2_ALTERACOES.md`.
