import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../managers/user_manager.dart';
import 'cart_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? redirectRoute;
  const LoginScreen({super.key, this.redirectRoute});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _isRegisterMode = false;

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Correo y contraseña son obligatorios');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('email', isEqualTo: email)
          .where('password', isEqualTo: password)
          .get();

      if (snapshot.docs.isEmpty) {
        setState(() => _error = 'Correo o contraseña incorrectos');
      } else {
        final userDoc = snapshot.docs.first;

        // 🔥 AQUI SE ARREGLA
        final userData = {
          'id': userDoc.id,
          ...userDoc.data(),
        };

        Provider.of<UserManager>(context, listen: false).login(userData);
        _navigateAfterAuth();
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }


  Future<void> _register() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Nombre, correo y contraseña son obligatorios');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Verificar si ya existe el email
      final exists = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('email', isEqualTo: email)
          .get();

      if (exists.docs.isNotEmpty) {
        setState(() => _error = 'Este correo ya está registrado');
        return;
      }

      final docRef = await FirebaseFirestore.instance.collection('usuarios').add({
        'nombre': name,
        'email': email,
        'password': password,
        'fechaRegistro': FieldValue.serverTimestamp(),
      });

      final userData = {
        'id': docRef.id,
        'nombre': name,
        'email': email,
      };

      Provider.of<UserManager>(context, listen: false).login(userData);
      _navigateAfterAuth();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateAfterAuth() {
    if (widget.redirectRoute != null && widget.redirectRoute == '/cart') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      );
    } else {
      Navigator.of(context).pop(); // vuelve a la pantalla anterior
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9C6ADE),
        title: Text(_isRegisterMode ? 'Registrarse' : 'Iniciar sesión'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              if (_isRegisterMode)
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                ),
              if (_isRegisterMode) const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 28),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _isRegisterMode ? _register : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C6ADE),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(_isRegisterMode ? 'Registrarse' : 'Iniciar Sesión'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        setState(() => _isRegisterMode = !_isRegisterMode);
                      },
                      child: Text(_isRegisterMode
                          ? '¿Ya tienes cuenta? Inicia sesión'
                          : '¿No tienes cuenta? Regístrate'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
