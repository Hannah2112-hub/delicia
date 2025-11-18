import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/user_manager.dart';
import 'login_screen.dart';
import 'admin_login_screen.dart';
import 'historial_pedidos_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userManager = Provider.of<UserManager>(context);
    final user = userManager.userData;

    // 🟡 Usuario NO autenticado
    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFEDE4FF),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_outline,
                    size: 100, color: Color(0xFF9C6ADE)),
                const SizedBox(height: 20),

                const Text(
                  'Inicia sesión para ver tu perfil',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    color: Color(0xFF7B4BCE),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C6ADE),
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.login),
                  label: const Text('Iniciar sesión o registrarse'),
                ),
                const SizedBox(height: 16),

                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const AdminLoginScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4B3B75),
                    side: const BorderSide(color: Color(0xFF4B3B75)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Soy Empleado'),
                ),
                const SizedBox(height: 20),

                const Card(
                  color: Color(0xFFF3E8FF),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Empleados: Use el botón "Soy Empleado" para acceder al panel administrativo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF4B3B75),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 🟢 Usuario autenticado
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        title: const Text(
          'Tu Perfil',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF9C6ADE),
        elevation: 3,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C6ADE), Color(0xFFBBA4F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding:
                  const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person,
                        size: 60, color: Color(0xFF9C6ADE)),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    user['nombre'] ?? 'Usuario',
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user['email'] ?? '',
                    style: const TextStyle(color: Colors.white70),
                  ),

                  if (user['rol'] == 'admin' || user['esEmpleado'] == true) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'EMPLEADO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 Datos del usuario
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person,
                          color: Color(0xFF9C6ADE)),
                      title: const Text('Nombre'),
                      subtitle: Text(user['nombre'] ?? '-'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.email,
                          color: Color(0xFF9C6ADE)),
                      title: const Text('Correo electrónico'),
                      subtitle: Text(user['email'] ?? '-'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.badge,
                          color: Color(0xFF9C6ADE)),
                      title: const Text('Rol'),
                      subtitle: Text(
                        (user['rol'] == 'admin' || user['esEmpleado'] == true)
                            ? 'Empleado/Administrador'
                            : 'Cliente',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 🔹 Panel del empleado (solo empleados)
            if (user['rol'] == 'admin' || user['esEmpleado'] == true) ...[
              const SizedBox(height: 20),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.admin_panel_settings,
                            color: Color(0xFF4B3B75)),
                        title: Text(
                          'Panel de Empleado',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Acceso a gestión de pedidos'),
                      ),
                      const SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                              context, '/home');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4B3B75),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Ir a Gestión de Pedidos'),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // 🔹 Historial solo para CLIENTES
            if (!(user['rol'] == 'admin' || user['esEmpleado'] == true)) ...[
              const SizedBox(height: 20),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading:
                      const Icon(Icons.history, color: Color(0xFF9C6ADE)),
                  title: const Text("Historial de pedidos"),
                  subtitle: const Text("Mira tus pedidos anteriores"),
                  onTap: () {
                    final email = user['email'];

                    if (email == null || email.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                "Error: no se encontró el correo del usuario")),
                      );
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            HistorialPedidosScreen(userEmail: email),
                      ),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 40),

            // 🔹 Cerrar sesión
            ElevatedButton.icon(
              onPressed: () {
                userManager.logout();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sesión cerrada correctamente'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9C6ADE),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 36, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 4,
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'Cerrar sesión',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
