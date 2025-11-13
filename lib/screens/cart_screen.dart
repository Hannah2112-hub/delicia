import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/cart_manager.dart';
import '../managers/user_manager.dart';
import 'login_screen.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _goToCheckout(BuildContext context, CartManager cart, UserManager userManager) {
    if (!userManager.isLoggedIn) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(redirectRoute: '/cart'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(cart: cart, userManager: userManager),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartManager>(context);
    final userManager = Provider.of<UserManager>(context);
    final cartItems = cart.rawItems;
    final products = cart.allProducts;

    return Scaffold(
      backgroundColor: const Color(0xFFEDE4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9C6ADE),
        title: const Text('Tu carrito'),
        elevation: 3,
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Text(
                'Tu carrito está vacío 🛒',
                style: TextStyle(
                  color: Color(0xFF7B4BCE),
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, i) {
                      final productId = cartItems.keys.elementAt(i);
                      final quantity = cartItems[productId]!;
                      final product = products[productId]!;

                      return Card(
                        elevation: 4,
                        shadowColor: const Color(0xFFBFA8F6),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              product.imageUrl ?? 'assets/images/logo.png',
                              width: 55,
                              height: 55,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          subtitle: Text(
                            'S/ ${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(color: Color(0xFF9C6ADE), fontWeight: FontWeight.w500),
                          ),
                          trailing: SizedBox(
                            width: 120,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () => cart.removeSingle(product.id),
                                  icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF9C6ADE)),
                                ),
                                Text('$quantity',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                IconButton(
                                  onPressed: () => cart.add(product.id),
                                  icon: const Icon(Icons.add_circle_outline, color: Color(0xFF9C6ADE)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF9C6ADE),
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('S/ ${cart.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: const Color(0xFF9C6ADE),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: ElevatedButton(
                    onPressed: () => _goToCheckout(context, cart, userManager),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF9C6ADE),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Proceder al Pago',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
