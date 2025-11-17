import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'catalog_screen.dart';
import 'perfil_screen.dart';
import 'tienda_screen.dart';
import 'order_management_screen.dart'; 
import '../managers/user_manager.dart';

class HomePage extends StatefulWidget {
  static const routeName = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  void _checkUserRole() {
    final userManager = Provider.of<UserManager>(context, listen: false);
    final user = userManager.userData;
    
    if (user != null) {
      final isAdmin = user['rol'] == 'admin' || user['esEmpleado'] == true;
      
      if (mounted) {
        setState(() {
          _isAdmin = isAdmin;
        });
      }
    }
  }

  // 👇 TABS DIFERENTES SEGÚN ROL
  List<Widget> get _tabs {
    if (_isAdmin) {
      return [
        const OrderManagementScreen(), // 👉 AQUÍ ya va el dashboard + pedidos
        const PerfilScreen(),
      ];
    } else {
      return const [
        CatalogScreen(),
        PerfilScreen(),
        TiendaScreen(),
      ];
    }
  }

  // 👇 ITEMS DE NAVEGACIÓN DIFERENTES SEGÚN ROL
  List<BottomNavigationBarItem> get _navItems {
    if (_isAdmin) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt), 
          label: 'Pedidos',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person), 
          label: 'Perfil',
        ),
      ];
    } else {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.storefront), 
          label: 'Catálogo'
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person), 
          label: 'Perfil'
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.map), 
          label: 'Cómo llegar'
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final userManager = Provider.of<UserManager>(context);
    
    // 👇 DETECCIÓN EN TIEMPO REAL
    if (userManager.isAdmin != _isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _isAdmin = userManager.isAdmin;
          if (!_isAdmin && _currentIndex >= 2) {
            _currentIndex = 0;
          }
        });
      });
    }

    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: _isAdmin ? const Color(0xFF4B3B75) : const Color(0xFF9C6ADE),
        unselectedItemColor: Colors.grey[600],
        onTap: (i) => setState(() => _currentIndex = i),
        items: _navItems,
      ),
    );
  }
}
