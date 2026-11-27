class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final Map<String, dynamic> variants;
  final String imageUrl;
  final String unit;
  final bool isOffer;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.variants,
    required this.imageUrl,
    required this.unit,
    required this.isOffer,
  });

  // الـ factory يجب أن يكون هنا، داخل الكلاس (قبل قوس الإغلاق الأخير)
  factory Product.fromFirestore(
    String id,
    Map<String, dynamic> data,
) {
  return Product(
    id: id,

    name:
        data['name']?.toString() ?? '',

    category:
        data['category']?.toString() ?? '',

    price:
        double.tryParse(
              data['price'].toString(),
            ) ??
            0.0,

    variants:
        data['variants'] is Map
            ? Map<String, dynamic>.from(
                data['variants'],
              )
            : {},

    imageUrl:
        data['imageUrl']?.toString() ??
            'https://via.placeholder.com/150',

    unit:
        data['unit']?.toString() ??
            'كيلو',

    isOffer:
        data['isOffer'] == true,
  );
}
} // <--- قوس إغلاق الكلاس الوحيد يكون هنا في النهاية