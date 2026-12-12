import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../modelos/pontuacao_modelo.dart';
import '../servicos/pontuacao_servico.dart';
import '../tema.dart';

class EcraPerfil extends StatefulWidget {
  const EcraPerfil({super.key});

  @override
  State<EcraPerfil> createState() => _EcraPerfilState();
}

class _EcraPerfilState extends State<EcraPerfil> {
  final ImagePicker _picker = ImagePicker();
  final PontuacaoServico _pontuacaoServico = PontuacaoServico();
  Uint8List? _imagemBytes;
  bool _aAtualizarFoto = false;

  User? get _user => FirebaseAuth.instance.currentUser;

  Future<void> _alterarFoto(ImageSource origem) async {
    try {
      final XFile? ficheiro = await _picker.pickImage(
        source: origem,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 70,
      );

      if (ficheiro == null) return;

      setState(() => _aAtualizarFoto = true);
      final bytes = await ficheiro.readAsBytes();
      final base64String = base64Encode(bytes);

      if (_user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(_user!.uid)
            // Sem Firebase Storage (plano Spark): a imagem já vem reduzida a
            // 300x300 pelo image_picker e fica em base64 (~30 KB) no documento.
            .set({'photoUrl': base64String}, SetOptions(merge: true));
      }

      if (mounted) {
        setState(() {
          _imagemBytes = bytes;
          _aAtualizarFoto = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avatar atualizado com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _aAtualizarFoto = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao selecionar imagem: $e')),
        );
      }
    }
  }

  /// Diálogo para editar o nome de utilizador, com validação (RC9).
  Future<void> _editarNome(String nomeAtual) async {
    final controlador = TextEditingController(text: nomeAtual);
    final formKey = GlobalKey<FormState>();

    final novoNome = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar nome'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controlador,
            autofocus: true,
            maxLength: 20,
            decoration: const InputDecoration(labelText: 'Nome de utilizador'),
            validator: validarNomeUtilizador,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controlador.text.trim());
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controlador.dispose();

    if (novoNome == null || novoNome == nomeAtual || _user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .set({'username': novoNome}, SetOptions(merge: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nome atualizado!')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível guardar. Verifica a ligação.')),
        );
      }
    }
  }

  void _mostrarOpcoesImagem() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tirar Fotografia (Câmara)'),
              onTap: () {
                Navigator.pop(ctx);
                _alterarFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da Galeria'),
              onTap: () {
                Navigator.pop(ctx);
                _alterarFoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _user?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        centerTitle: true,
      ),
      body: uid.isEmpty
          ? const Center(child: Text('Inicia sessão para veres o teu perfil.'))
          : Column(
        children: [
          const SizedBox(height: 20),
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .snapshots(),
            builder: (context, snapshot) {
              final dados =
              snapshot.data?.data() as Map<String, dynamic>?;
              final username = dados?['username'] as String? ?? 'Estudante';
              final email = dados?['email'] ?? _user?.email ?? '';
              final photoBase64 = dados?['photoUrl'] as String?;

              Uint8List? avatarAtual = _imagemBytes;
              if (avatarAtual == null &&
                  photoBase64 != null &&
                  photoBase64.isNotEmpty) {
                try {
                  avatarAtual = base64Decode(photoBase64);
                } catch (_) {}
              }

              return Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        backgroundImage: avatarAtual != null
                            ? MemoryImage(avatarAtual)
                            : null,
                        child: avatarAtual == null
                            ? Icon(Icons.person,
                            size: 52, color: Theme.of(context).colorScheme.onSurface)
                            : null,
                      ),
                      FloatingActionButton.small(
                        onPressed:
                        _aAtualizarFoto ? null : _mostrarOpcoesImagem,
                        backgroundColor: CoresPixel.azul,
                        child: _aAtualizarFoto
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: CoresPixel.texto,
                          ),
                        )
                            : const Icon(Icons.camera_alt,
                            color: CoresPixel.texto, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        username,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        tooltip: 'Editar nome',
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => _editarNome(username),
                      ),
                    ],
                  ),
                  Text(
                    email,
                    style: const TextStyle(color: Colors.white60),
                  ),
                ],
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Histórico de Partidas',
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<PontuacaoModelo>>(
              stream: _pontuacaoServico.streamHistoricoUtilizador(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Não foi possível carregar o histórico.'),
                  );
                }

                final partidas = snapshot.data ?? [];
                if (partidas.isEmpty) {
                  return const Center(
                    child: Text('Ainda não jogaste nenhuma partida.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: partidas.length,
                  itemBuilder: (context, index) {
                    final p = partidas[index];
                    final dataFormatada =
                        '${p.timestamp.day.toString().padLeft(2, '0')}/${p.timestamp.month.toString().padLeft(2, '0')}/${p.timestamp.year}';

                    return Card(
                      color: Theme.of(context).colorScheme.surface,
                      child: ListTile(
                        leading: const Icon(Icons.sports_esports,
                            color: CoresPixel.ciano),
                        title: Text(p.concluido
                            ? '${p.score} pts · ${'★' * p.estrelas}'
                            : 'Chegou atrasado'),
                        subtitle: Text(
                            'Nível ${p.levelReached} • $dataFormatada'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Regras do nome de utilizador. Função pública para poder ser testada.
String? validarNomeUtilizador(String? valor) {
  final nome = valor?.trim() ?? '';
  if (nome.isEmpty) return 'O nome não pode estar vazio';
  if (nome.length < 3) return 'Mínimo de 3 caracteres';
  if (nome.length > 20) return 'Máximo de 20 caracteres';
  return null;
}
