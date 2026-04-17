// controllers/auth_controller.dart
// Controlador de autenticação: login, cadastro, recuperação de senha

import 'package:flutter/foundation.dart';
import '../models/user.dart';

class AuthController extends ChangeNotifier {
  // ── Armazenamento em memória ──────────────────────────────────────────────
  // Lista começa vazia — usuários são criados via tela de cadastro em runtime
  final List<User> _users = [];

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // ── LOGIN ─────────────────────────────────────────────────────────────────
  /// Retorna null em caso de sucesso ou mensagem de erro.
  String? login(String email, String password) {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return 'Preencha todos os campos.';
    }
    if (!_isValidEmail(email)) {
      return 'E-mail inválido.';
    }

    final user = _users.where(
      (u) => u.email.toLowerCase() == email.toLowerCase().trim() &&
          u.password == password,
    );

    if (user.isEmpty) {
      return 'E-mail ou senha incorretos.';
    }

    _currentUser = user.first;
    notifyListeners();
    return null; // sucesso
  }

  // ── CADASTRO ──────────────────────────────────────────────────────────────
  String? register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) {
    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        phone.trim().isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      return 'Preencha todos os campos.';
    }
    if (!_isValidEmail(email)) return 'E-mail inválido.';
    if (password != confirmPassword) return 'As senhas não coincidem.';
    if (password.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';
    if (_users.any((u) => u.email.toLowerCase() == email.toLowerCase())) {
      return 'E-mail já cadastrado.';
    }

    final newUser = User(
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      password: password,
    );
    _users.add(newUser);
    notifyListeners();
    return null; // sucesso
  }

  // ── RECUPERAÇÃO DE SENHA ──────────────────────────────────────────────────
  String? forgotPassword(String email) {
    if (email.trim().isEmpty) return 'Informe seu e-mail.';
    if (!_isValidEmail(email)) return 'E-mail inválido.';
    final exists = _users.any(
      (u) => u.email.toLowerCase() == email.toLowerCase().trim(),
    );
    if (!exists) return 'E-mail não encontrado.';
    // Simulação de envio
    return null; // sucesso
  }

  // ── LOGOUT ────────────────────────────────────────────────────────────────
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // ── BUSCAR USUÁRIO POR ID ─────────────────────────────────────────────────
  User? getUserById(String id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(email.trim());
  }
}
