import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../managers/cart_manager.dart';
import '../managers/user_manager.dart';

class CheckoutScreen extends StatefulWidget {
  final CartManager cart;
  final UserManager userManager;

  const CheckoutScreen({super.key, required this.cart, required this.userManager});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedMethod = 'Tarjeta de crédito';
  bool _isProcessing = false;

  Future<void> _confirmOrder() async {
    setState(() => _isProcessing = true);
    try {
      final orderData = {
        'user': widget.userManager.userData,
        'items': widget.cart.rawItems.entries.map((e) {
          final product = widget.cart.allProducts[e.key];
          return {
            'productId': e.key,
            'name': product?.name,
            'price': product?.price,
            'quantity': e.value,
          };
        }).toList(),
        'total': widget.cart.totalAmount,
        'metodo_pago': _selectedMethod,
        'estado': 'pendiente',
        'timestamp': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('orders').add(orderData);
      widget.cart.clear();

      if (!mounted) return;
      setState(() => _isProcessing = false);

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('🎉 Pedido realizado con éxito'),
          content: const Text('Gracias por tu compra. Tu pedido está siendo procesado.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Aceptar', style: TextStyle(color: Color(0xFF9C6ADE))),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar el pedido: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;

    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        title: const Text('Confirmar Pedido'),
        backgroundColor: const Color(0xFF9C6ADE),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Resumen del Pedido',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...cart.rawItems.entries.map((e) {
                      final product = cart.allProducts[e.key];
                      return ListTile(
                        title: Text(product?.name ?? ''),
                        trailing: Text('x${e.value} - S/ ${(product?.price ?? 0) * e.value}'),
                      );
                    }),
                    const Divider(),
                    Text(
                      'Total: S/ ${cart.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF9C6ADE),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Selecciona un método de pago:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [
                _paymentChip('Tarjeta de crédito'),
                _paymentChip('Efectivo'),
                _paymentChip('Yape / Plin'),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _isProcessing ? null : _confirmOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9C6ADE),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isProcessing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Confirmar Pedido',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentChip(String label) {
    final isSelected = _selectedMethod == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF9C6ADE),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
      onSelected: (_) => setState(() => _selectedMethod = label),
    );
  }
}
