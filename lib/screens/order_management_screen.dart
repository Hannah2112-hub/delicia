import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OrderManagementScreen extends StatelessWidget {
  const OrderManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Pedidos'),
        backgroundColor: const Color(0xFF4B3B75),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snapshot.data!.docs;

          if (pedidos.isEmpty) {
            return const Center(
              child: Text('No hay pedidos'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildDashboard(pedidos),

              const SizedBox(height: 20),

              ...pedidos.map((doc) {
                final pedido = doc.data() as Map<String, dynamic>;
                final pedidoId = doc.id;
                return _buildPedidoCard(pedido, pedidoId, context);
              }).toList(),
            ],
          );
        },
      ),
    );
  }

  // -----------------------------------------------------
  // DASHBOARD RESUMEN
  // -----------------------------------------------------
  Widget _buildDashboard(List<QueryDocumentSnapshot> pedidos) {
    int pendientes = 0;
    int preparando = 0;
    int listo = 0;
    int entregado = 0;

    for (var p in pedidos) {
      final estado = (p.data() as Map<String, dynamic>)['estado'];
      switch (estado) {
        case 'pendiente': pendientes++; break;
        case 'preparando': preparando++; break;
        case 'listo': listo++; break;
        case 'entregado': entregado++; break;
      }
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildDashboardCard('Pendientes', pendientes, Colors.orange),
            _buildDashboardCard('Preparando', preparando, Colors.blue),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildDashboardCard('Listos', listo, Colors.green),
            _buildDashboardCard('Entregados', entregado, Colors.grey),
          ],
        ),
      ],
    );
  }

  Widget _buildDashboardCard(String title, int value, Color color) {
    return Expanded(
      child: Container(
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value.toString(),
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color)),
              Text(title, style: TextStyle(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------
  // TARJETA DE CADA PEDIDO
  // -----------------------------------------------------
  Widget _buildPedidoCard(Map<String, dynamic> pedido, String pedidoId, BuildContext context) {
    final fecha = pedido['timestamp'] != null
        ? DateFormat('dd/MM/yyyy HH:mm').format((pedido['timestamp'] as Timestamp).toDate())
        : 'Fecha no disponible';

    final estado = pedido['estado'] ?? 'pendiente';
    final total = pedido['total']?.toString() ?? '0.00';
    final cliente = pedido['user']?['nombre'] ?? 'Cliente no registrado';

    Color getEstadoColor(String estado) {
      switch (estado) {
        case 'pendiente': return Colors.orange;
        case 'preparando': return Colors.blue;
        case 'listo': return Colors.green;
        case 'entregado': return Colors.grey;
        default: return Colors.grey;
      }
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pedido #${pedidoId.substring(0, 8)}'),
                Text(fecha, style: const TextStyle(color: Colors.grey)),
              ],
            ),

            const SizedBox(height: 8),
            Text("Cliente: $cliente"),

            const SizedBox(height: 12),

            // -----------------------------------------------------
            // HISTORIAL VISUAL DE ESTADO (LÍNEA DE TIEMPO)
            // -----------------------------------------------------
            _buildTimeline(estado),

            const SizedBox(height: 12),

            // Botones
            Row(
              children: [
                if (estado == 'pendiente')
                  _buildActionButton('Preparar', Colors.blue,
                      () => _actualizarEstado(pedidoId, 'preparando')),
                if (estado == 'preparando')
                  _buildActionButton('Listo', Colors.green,
                      () => _actualizarEstado(pedidoId, 'listo')),
                if (estado == 'listo')
                  _buildActionButton('Entregado', Colors.grey,
                      () => _actualizarEstado(pedidoId, 'entregado')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------------------
  // LÍNEA DE TIEMPO DEL ESTADO
  // -----------------------------------------------------
  Widget _buildTimeline(String estadoActual) {
    final estados = ['pendiente', 'preparando', 'listo', 'entregado'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: estados.map((e) {
        final isActive = estados.indexOf(e) <= estados.indexOf(estadoActual);

        return Column(
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: isActive ? _colorFor(e) : Colors.grey.shade300,
            ),
            const SizedBox(height: 4),
            Text(
              e,
              style: TextStyle(fontSize: 10, color: isActive ? _colorFor(e) : Colors.grey),
            ),
          ],
        );
      }).toList(),
    );
  }

  Color _colorFor(String estado) {
    switch (estado) {
      case 'pendiente': return Colors.orange;
      case 'preparando': return Colors.blue;
      case 'listo': return Colors.green;
      case 'entregado': return Colors.grey;
      default: return Colors.grey;
    }
  }

  // Botones
  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: color),
        child: Text(text),
      ),
    );
  }

  void _actualizarEstado(String id, String estado) {
    FirebaseFirestore.instance.collection('orders').doc(id).update({
      'estado': estado,
    });
  }
}
