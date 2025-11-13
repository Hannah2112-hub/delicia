import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/cart_manager.dart';

class OrderSummaryScreen extends StatelessWidget {
  const OrderSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartManager>(context);
    final cartItems = cart.rawItems;
    final products = cart.allProducts;

    return Scaffold(
      backgroundColor: const Color(0xFFEDE4FF),
      appBar: AppBar(
        title: const Text('Resumen del pedido'),
        backgroundColor: const Color(0xFF9C6ADE),
        elevation: 3,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tus productos:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF6E4BBE)),
            ),
            const SizedBox(height: 10),

            // 🛍 Lista de productos
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, i) {
                  final productId = cartItems.keys.elementAt(i);
                  final quantity = cartItems[productId]!;
                  final product = products[productId]!;

                  return Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          product.imageUrl ?? 'assets/images/logo.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                      subtitle: Text('Cantidad: $quantity'),
                      trailing: Text(
                        'S/ ${(product.price * quantity).toStringAsFixed(2)}',
                        style: const TextStyle(color: Color(0xFF9C6ADE), fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // 💳 Selección de método de pago
            const Text(
              'Método de pago:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6E4BBE)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(border: InputBorder.none),
                items: const [
                  DropdownMenuItem(value: 'tarjeta', child: Text('💳 Tarjeta de crédito / débito')),
                  DropdownMenuItem(value: 'yape', child: Text('📱 Yape / Plin')),
                  DropdownMenuItem(value: 'contraentrega', child: Text('💵 Pago contra entrega')),
                ],
                onChanged: (_) {},
                hint: const Text('Selecciona un método de pago'),
              ),
            ),

            const SizedBox(height: 20),

            // 💰 Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total a pagar:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                Text('S/ ${cart.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF9C6ADE))),
              ],
            ),

            const SizedBox(height: 25),

            // 🟣 Botón confirmar pedido
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  _showSuccessDialog(context, cart);
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirmar pedido'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C6ADE),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Diálogo de pedido realizado con éxito
  void _showSuccessDialog(BuildContext context, CartManager cart) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: StatefulBuilder(
          builder: (context, setState) {
            bool showCheck = false;

            Future.delayed(const Duration(milliseconds: 200), () {
              setState(() => showCheck = true);
            });

            return AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(24),
              height: 280,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedOpacity(
                    opacity: showCheck ? 1 : 0,
                    duration: const Duration(milliseconds: 600),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF9C6ADE),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '¡Pedido realizado con éxito!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF6E4BBE),
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gracias por tu compra. Tu pedido será procesado en breve.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      cart.clear();
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9C6ADE),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Volver al inicio'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

}
