/// Regras de validação dos formulários.
/// Cada função devolve null se o valor é válido, ou a mensagem de erro.
class Validadores {
  static String? username(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Indica um nome de utilizador.';
    if (t.length < 3) return 'Mínimo de 3 caracteres.';
    if (t.length > 20) return 'Máximo de 20 caracteres.';
    return null;
  }

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Indica o teu e-mail.';
    final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
    if (!valido) return 'E-mail inválido.';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Indica a palavra-passe.';
    if (v.length < 6) return 'Mínimo de 6 caracteres.';
    return null;
  }
}