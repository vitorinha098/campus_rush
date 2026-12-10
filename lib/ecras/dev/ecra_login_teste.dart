import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../modelos/utilizador_modelo.dart';
import '../../tema.dart';

/// ⚠️ ECRÃ TEMPORÁRIO (Elemento 2) – só para testar o jogo enquanto o login
/// do Elemento 1 não está integrado. APAGAR depois do merge, juntamente com
/// a rota `/login-teste` em rotas.dart.
class EcraLoginTeste extends StatefulWidget {
  const EcraLoginTeste({super.key});

  @override
  State<EcraLoginTeste> createState() => _EcraLoginTesteState();
}

class _EcraLoginTesteState extends State<EcraLoginTeste> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _aCarregar = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _executar({required bool criarConta}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _aCarregar = true;
      _erro = null;
    });

    try {
      final auth = FirebaseAuth.instance;
      final cred = criarConta
          ? await auth.createUserWithEmailAndPassword(
              email: _email.text.trim(), password: _password.text)
          : await auth.signInWithEmailAndPassword(
              email: _email.text.trim(), password: _password.text);

      await _garantirDocumentoUtilizador(cred.user!);
      if (mounted) context.go('/niveis');
    } on FirebaseAuthException catch (e) {
      setState(() => _erro = e.message ?? e.code);
    } catch (e) {
      setState(() => _erro = 'Erro: $e');
    } finally {
      if (mounted) setState(() => _aCarregar = false);
    }
  }

  /// As regras do Firestore exigem users/{uid} com role 'player'.
  Future<void> _garantirDocumentoUtilizador(User user) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    if ((await ref.get()).exists) return;
    final email = user.email ?? '';
    await ref.set(UtilizadorModelo(
      uid: user.uid,
      email: email,
      username: email.split('@').first,
      role: 'player',
      isBlocked: false,
      createdAt: DateTime.now(),
    ).toMap());
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Login de teste (temporário)')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (user != null) ...[
                    Text('Sessão iniciada: ${user.email}', textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        setState(() {});
                      },
                      child: const Text('Terminar sessão'),
                    ),
                    const Divider(height: 32),
                  ],
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Email inválido' : null,
                  ),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (v) =>
                        (v == null || v.length < 6) ? 'Mínimo de 6 caracteres' : null,
                  ),
                  const SizedBox(height: 16),
                  if (_erro != null)
                    Text(_erro!, style: const TextStyle(color: CoresPixel.laranja)),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _aCarregar ? null : () => _executar(criarConta: false),
                    child: _aCarregar
                        ? const SizedBox(
                            height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Entrar'),
                  ),
                  OutlinedButton(
                    onPressed: _aCarregar ? null : () => _executar(criarConta: true),
                    child: const Text('Criar conta de teste'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
