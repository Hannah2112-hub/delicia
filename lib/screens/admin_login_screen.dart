import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../managers/user_manager.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _loginAdmin() async {
    // Validación básica
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      _showError('Por favor completa todos los campos');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      // 👇 CREDENCIALES FIJAS DEL ADMIN (SOLO FIRESTORE)
      final adminEmail = 'admin@delicia.com';
      final adminPassword = 'delicia123';
      
      if (_emailCtrl.text != adminEmail || _passCtrl.text != adminPassword) {
        _showError('Credenciales de administrador incorrectas');
        return;
      }

      // 👇 VERIFICAR SI EL ADMIN YA EXISTE EN FIRESTORE
      final adminQuery = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('email', isEqualTo: adminEmail)
          .where('rol', isEqualTo: 'admin')
          .get();

      String adminId;
      
      if (adminQuery.docs.isEmpty) {
        // 👇 CREAR ADMIN SI NO EXISTE
        final newAdmin = await FirebaseFirestore.instance.collection('usuarios').add({
          'nombre': 'Administrador Delicia',
          'email': adminEmail,
          'rol': 'admin',
          'esEmpleado': true,
          'fechaRegistro': FieldValue.serverTimestamp(),
          'ultimoAcceso': FieldValue.serverTimestamp(),
        });
        adminId = newAdmin.id;
      } else {
        adminId = adminQuery.docs.first.id;
        
        // 👇 ACTUALIZAR ÚLTIMO ACCESO
        await FirebaseFirestore.instance.collection('usuarios').doc(adminId).update({
          'ultimoAcceso': FieldValue.serverTimestamp(),
        });
      }

      // 👇 OBTENER DATOS DEL ADMIN
      final adminDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(adminId)
          .get();

      if (adminDoc.exists) {
        final adminData = adminDoc.data()!;
        
        // 👇 LOGIN EN USER MANAGER
        Provider.of<UserManager>(context, listen: false).login(adminData);
        
        _showSuccess('Bienvenido, Administrador');
        
        await Future.delayed(const Duration(milliseconds: 1500));
        
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        _showError('Error al cargar datos de administrador');
      }
      
    } catch (e) {
      _showError('Error inesperado: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _fillTestCredentials() {
    setState(() {
      _emailCtrl.text = 'admin@delicia.com';
      _passCtrl.text = 'delicia123';
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE4FF),
      appBar: AppBar(
        title: const Text('Acceso Empleado'),
        backgroundColor: const Color(0xFF4B3B75),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Icon(
                      Icons.admin_panel_settings,
                      size: 80,
                      color: const Color(0xFF4B3B75).withOpacity(0.8),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Acceso para Empleados',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4B3B75),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ingresa con tus credenciales autorizadas',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Email administrativo',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      TextField(
                        controller: _passCtrl,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                                          
                      const SizedBox(height: 20),
                      
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _loginAdmin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4B3B75),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Ingresar como Empleado',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              const Card(
                color: Color(0xFFF3E8FF),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Información:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B3B75)),
                      ),
                      SizedBox(height: 8),
                      Text('• Solo personal autorizado'),
                      Text('• Acceso a gestión de productos y pedidos'),
                      Text('• Credenciales proporcionadas por administración'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}