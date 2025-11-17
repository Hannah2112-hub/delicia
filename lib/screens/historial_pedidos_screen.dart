import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Para formatear la fecha

class HistorialPedidosScreen extends StatelessWidget {
  final String userEmail;

  const HistorialPedidosScreen({
    super.key,
    required this.userEmail,
  });

  Stream<QuerySnapshot> _loadUserOrders() {
    return FirebaseFirestore.instance
        .collection('orders')
        .where('user.email', isEqualTo: userEmail)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    if (userEmail.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text("Error: Email inválido."),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Historial de pedidos"),
        backgroundColor: const Color(0xFF9C6ADE),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _loadUserOrders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text("Error cargando pedidos"),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No tienes pedidos aún"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final pedido = docs[i].data() as Map<String, dynamic>;

              // Timestamp convertido a DateTime
              final timestamp = pedido['timestamp'] as Timestamp;
              final fecha = timestamp.toDate();
              final fechaFormateada = DateFormat('dd/MM/yyyy – HH:mm').format(fecha);

              final total = pedido['total'] ?? 0.0;
              final estado = pedido['estado'] ?? "Completado";

              // Items del pedido
              final items = (pedido['items'] as List<dynamic>?) ?? [];

              // ID corto
              final pedidoIdCorto = docs[i].id.substring(0, 6);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 5,
                child: ExpansionTile(
                  leading: const Icon(Icons.receipt_long, color: Color(0xFF9C6ADE)),
                  title: Text(
                    "Pedido #$pedidoIdCorto",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    "Fecha: $fechaFormateada\nTotal: S/.${total.toStringAsFixed(2)}",
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: estado == "Completado"
                          ? Colors.green[100]
                          : Colors.orange[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      estado,
                      style: TextStyle(
                        color: estado == "Completado"
                            ? Colors.green[800]
                            : Colors.orange[800],
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  children: items.map((item) {
                    final mapItem = item as Map<String, dynamic>;
                    final name = mapItem['name'] ?? 'Producto';
                    final quantity = mapItem['quantity'] ?? 1;
                    final price = mapItem['price'] ?? 0.0;
                    return ListTile(
                      title: Text(name),
                      subtitle: Text(
                          "Cantidad: $quantity | Precio: S/.${price.toStringAsFixed(2)}"),
                      leading: const Icon(Icons.check_circle_outline,
                          color: Color(0xFFBBA4F5)),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
