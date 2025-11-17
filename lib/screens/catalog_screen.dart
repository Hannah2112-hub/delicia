import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart'; 
import '../data/sample_data.dart';
import '../managers/cart_manager.dart';
import '../managers/user_manager.dart';
import '../widgets/product_item.dart';
import 'cart_screen.dart';
import 'login_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late List<Product> items;

  @override
  void initState() {
    super.initState();
    items = SampleData.products();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CartManager>(context, listen: false).indexProducts(items);
    });
  }

  void _goToCart(BuildContext context) {
    final userManager = Provider.of<UserManager>(context, listen: false);

    if (!userManager.isLoggedIn) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(redirectRoute: '/cart'),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartManager>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delicia - Catálogo'),
        backgroundColor: const Color(0xFF9C6ADE),
        elevation: 3,
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart, size: 26),
                if (cart.rawItems.values.fold<int>(0, (a, b) => a + b) > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.white,
                      child: Text(
                        cart.rawItems.values.fold<int>(0, (a, b) => a + b).toString(),
                        style: const TextStyle(
                          fontSize: 10, 
                          color: Color(0xFF9C6ADE),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => _goToCart(context),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E8FF), Color(0xFFEDE4FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => ProductItem(product: items[i]),
        ),
      ),
    );
  }
}