import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/validadores.dart';

class EcraRecuperarPassword extends StatefulWidget {
  const EcraRecuperarPassword({super.key});

  @override
  State<EcraRecuperarPassword> createState() => _EcraRecuperarPasswordState();
}

class _EcraRecuperarPasswordState extends State<EcraRecuperarPassword> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _aCarregar = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _aCarregar = true);
    final erro =
        await context.read<AuthProvider>().recuperarPassword(_emailCtrl.text);
    if (!mounted) return;
    setState(() => _aCarregar = false);

    final mensagem = erro ??
        'Se o e-mail existir, vais receber um link para redefinir a palavra-passe.';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));

    if (erro == null) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar palavra-passe'),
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
                    const Text(
                      'Indica o e-mail da tua conta e enviamos-te um link '
                      'para escolheres uma nova palavra-passe.',
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      key: const Key('recuperar_email'),
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: Validadores.email,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('recuperar_enviar'),
                      onPressed: _aCarregar ? null : _enviar,
                      child: _aCarregar
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Enviar link'),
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