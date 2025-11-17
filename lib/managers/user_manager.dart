import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserManager extends ChangeNotifier {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  Map<String, dynamic>? get userData => _userData;
  bool get isLoggedIn => _userData != null;
  bool get isLoading => _isLoading;

  // 👇 NUEVO: Verificar si es admin
  bool get isAdmin {
    if (_userData == null) return false;
    return _userData!['rol'] == 'admin' || _userData!['esEmpleado'] == true;
  }

  UserManager() {
    _checkCurrentUser();
  }

  // 👇 NUEVO: Verificar si hay usuario en Firestore basado en ID persistente
  Future<void> _checkCurrentUser() async {
    // Puedes implementar persistencia local aquí si quieres
    // Por ahora, siempre empezamos sin usuario
    _isLoading = false;
    notifyListeners();
  }

  void login(Map<String, dynamic> user) {
    _userData = user;
    _isLoading = false;
    notifyListeners();
  }

  void logout() {
    _userData = null;
    notifyListeners();
  }

  // 👇 NUEVO: Actualizar datos del usuario desde Firestore
  Future<void> refreshUserData() async {
    if (_userData != null && _userData!['id'] != null) {
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(_userData!['id'])
            .get();
            
        if (userDoc.exists) {
          _userData = userDoc.data();
          notifyListeners();
        }
      } catch (e) {
        print('Error refreshing user data: $e');
      }
    }
  }
}