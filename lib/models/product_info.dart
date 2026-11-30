class ProductInfo {
  const ProductInfo({required this.name, this.brand});

  final String name;
  final String? brand;

  String get label => brand == null ? name : '$name · $brand';
}
