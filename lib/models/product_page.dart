import 'product.dart';

/// Wrapper of the list and search endpoints:
/// {"products": [...], "total": 194, "skip": 0, "limit": 30}
class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total; // how many products exist on the server
  final int skip; // how many were skipped before this page
  final int limit; // page size that was asked for

  factory ProductPage.fromJson(Map<String, dynamic> json) => ProductPage(
        // Reuse Product.fromJson: one place knows how a product looks.
        products: (json['products'] as List)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: json['total'] as int,
        skip: json['skip'] as int,
        limit: json['limit'] as int,
      );
}
