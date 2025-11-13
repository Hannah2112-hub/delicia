import 'package:flutter/material.dart';
import '../models/product.dart';

class CartManager with ChangeNotifier {
  final Map<String, int> _items = {}; // id -> cantidad
  final Map<String, Product> _products = {}; // id -> producto

  Map<String, int> get rawItems => _items;
  Map<String, Product> get allProducts => _products;

  // Indexa los productos para poder buscarlos luego
  void indexProducts(List<Product> products) {
    for (var product in products) {
      _products[product.id] = product;
    }
  }

  // Agregar un producto
  void add(String productId) {
    _items.update(productId, (qty) => qty + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  // Quitar una unidad del producto
  void removeSingle(String productId) {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]! > 1) {
      _items.update(productId, (qty) => qty - 1);
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  // Eliminar un producto completamente
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Vaciar carrito
  void clear() {
    _items.clear();
    notifyListeners();
  }

  // 🔢 Cálculo del total
  double get totalAmount {
    double total = 0.0;
    _items.forEach((productId, quantity) {
      final product = _products[productId];
      if (product != null) {
        total += product.price * quantity;
      }
    });
    return total;
  }
}
