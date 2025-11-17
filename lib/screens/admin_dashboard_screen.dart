import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<Map<String, dynamic>> _loadDashboardData() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final ordersQuery = await FirebaseFirestore.instance
        .collection('pedidos')
        .where('fecha', isGreaterThanOrEqualTo: startOfDay)
        .get();

    int totalPedidos = ordersQuery.docs.length;
    int pendientes = 0;
    int entregados = 0;
    double totalVendido = 0.0;

    Map<String, int> productoConteo = {};

    for (var doc in ordersQuery.docs) {
      final data = doc.data();

      // Conteo por estado
      if (data['estado'] == 'pendiente') pendientes++;
      if (data['estado'] == 'entregado') entregados++;

      // Total vendido
      if (data['total'] != null) {
        totalVendido += (data['total'] as num).toDouble();
      }

      // Productos más vendidos
      if (data['productos'] != null) {
        for (var p in data['productos']) {
          String nombre = p['nombre'];
          int cantidad = p['cantidad'];

          productoConteo[nombre] = (productoConteo[nombre] ?? 0) + cantidad;
        }
      }
    }

    // Ordenar top 3
    var topProductos = productoConteo.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'totalPedidos': totalPedidos,
      'pendientes': pendientes,
      'entregados': entregados,
      'totalVendido': totalVendido,
      'topProductos': topProductos.take(3).toList(),
    };
  }

  Widget _card(String title, String value, Color color) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(title,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 10),
            Text(value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: const Color(0xFF4B3B75),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _loadDashboardData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF4B3B75)));
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // GRID
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _card("Pedidos hoy", "${data['totalPedidos']}", Colors.purple),
                    _card("Total vendido", "S/. ${data['totalVendido'].toStringAsFixed(2)}", Colors.green),
                    _card("Pendientes", "${data['pendientes']}", Colors.orange),
                    _card("Entregados", "${data['entregados']}", Colors.blue),
                  ],
                ),

                const SizedBox(height: 20),
                const Text("Top productos del día",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                const SizedBox(height: 12),

                ...List.generate(data['topProductos'].length, (i) {
                  final item = data['topProductos'][i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.purple.shade100,
                      child: Text("${i + 1}"),
                    ),
                    title: Text(item.key),
                    trailing: Text("x${item.value}"),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
