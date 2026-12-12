import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/validadores.dart';

class EcraRegisto extends StatefulWidget {
  const EcraRegisto({super.key});

  @override
  State<EcraRegisto> createState() => _EcraRegistoState();
}

class _EcraRegistoState extends State<EcraRegisto> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmaCtrl = TextEditingController();
  bool _aCarregar = false;
  bool _esconder = true;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmaCtrl.dispose();
    super.dispose();
  }

  Future<void> _registar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _aCarregar = true);
    final erro = await context.read<AuthProvider>().registar(
          _emailCtrl.text,
          _passCtrl.text,
          _usernameCtrl.text,
        );
    if (!mounted) return;
    setState(() => _aCarregar = false);

    if (erro != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erro)));
    }
    // Sucesso: o registo já inicia sessão e o router leva para /menu.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar conta'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('registo_username'),
                      controller: _usernameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nome de utilizador',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: Validadores.username,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('registo_email'),
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: Validadores.email,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('registo_password'),
                      controller: _passCtrl,
                      obscureText: _esconder,
                      decoration: InputDecoration(
                        labelText: 'Palavra-passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_esconder
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _esconder = !_esconder),
                        ),
                      ),
                      validator: Validadores.password,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('registo_confirma'),
                      controller: _confirmaCtrl,
                      obscureText: _esconder,
                      decoration: const InputDecoration(
                        labelText: 'Confirmar palavra-passe',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v != _passCtrl.text
                          ? 'As palavras-passe não coincidem.'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('registo_criar'),
                      onPressed: _aCarregar ? null : _registar,
                      child: _aCarregar
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Criar conta'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Já tens conta? Entra'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}