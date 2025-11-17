class Product {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final bool? isActive; // 👈 NUEVO CAMPO

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.isActive = true, // 👈 VALOR POR DEFECTO
  });
}