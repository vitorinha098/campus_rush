import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/validadores.dart';

class EcraLogin extends StatefulWidget {
  const EcraLogin({super.key});

  @override
  State<EcraLogin> createState() => _EcraLoginState();
}

class _EcraLoginState extends State<EcraLogin> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _aCarregar = false;
  bool _esconder = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _aCarregar = true);
    final erro = await context
        .read<AuthProvider>()
        .login(_emailCtrl.text, _passCtrl.text);
    if (!mounted) return;
    setState(() => _aCarregar = false);

    if (erro != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erro)));
    }
    // Se correu bem não é preciso navegar: o router deteta a sessão
    // e redireciona sozinho para /menu.
  }

  @override
  Widget build(BuildContext context) {
    final bloqueado = context.watch<AuthProvider>().foiBloqueado;
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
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
                    Icon(Icons.school, size: 72, color: cores.primary),
                    const SizedBox(height: 8),
                    Text(
                      'Campus Rush',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 32),
                    if (bloqueado) ...[
                      Card(
                        color: cores.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'A tua conta foi bloqueada por um administrador.',
                            style: TextStyle(color: cores.onErrorContainer),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const Key('login_email'),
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
                      key: const Key('login_password'),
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
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/recuperar-password'),
                        child: const Text('Esqueci-me da palavra-passe'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      key: const Key('login_entrar'),
                      onPressed: _aCarregar ? null : _entrar,
                      child: _aCarregar
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Entrar'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go('/registo'),
                      child: const Text('Ainda não tens conta? Regista-te'),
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