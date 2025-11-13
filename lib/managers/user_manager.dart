import 'package:flutter/material.dart';

class UserManager extends ChangeNotifier {
  Map<String, dynamic>? _userData;

  Map<String, dynamic>? get userData => _userData;
  bool get isLoggedIn => _userData != null;

  void login(Map<String, dynamic> user) {
    _userData = user;
    notifyListeners();
  }

  void logout() {
    _userData = null;
    notifyListeners();
  }
}
