import '../models/product.dart';

class SampleData {
  static List<Product> products() {
    return [
      Product(id: 'p1', name: 'Torta de Chocolate', price: 45.5, imageUrl: 'assets/images/torta_chocolate.png'),
      Product(id: 'p2', name: 'Cheesecake de Fresas', price: 39.9, imageUrl: 'assets/images/cheesecake_fresa.png'),
      Product(id: 'p3', name: 'Pie de Manzana', price: 32.0, imageUrl: 'assets/images/pie_manzana.png'),
      Product(id: 'p4', name: 'Brownie Clásico', price: 12.0, imageUrl: 'assets/images/brownie.png'),
      Product(id: 'p5', name: 'Galletas Mix', price: 8.5, imageUrl: 'assets/images/galletas_mix.png'),
      Product(id: 'p6', name: 'Cupcake de Vainilla', price: 9.9, imageUrl: 'assets/images/cupcake_vainilla.png'),
      Product(id: 'p7', name: 'Tarta de Frutilla', price: 28.5, imageUrl: 'assets/images/tarta_frutilla.png'),
      Product(id: 'p8', name: 'Muffin de Arándanos', price: 10.5, imageUrl: 'assets/images/muffin_arandanos.png'),
      Product(id: 'p9', name: 'Roll de Canela', price: 7.9, imageUrl: 'assets/images/roll_canela.png'),
      Product(id: 'p10', name: 'Pastel de Limón', price: 20.0, imageUrl: 'assets/images/pastel_limon.png'),
    ];
  }
}
