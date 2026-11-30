import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/details_cubit.dart';
import '../data/product_api.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../widgets/message_view.dart';
import '../widgets/star_rating.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.title});

  final String title;

  static Future<void> open(BuildContext context, Product product) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (c) => DetailsCubit(c.read<ProductApi>(), product.id)..load(),
          child: DetailsScreen(title: product.title),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
      body: BlocBuilder<DetailsCubit, DetailsState>(
        builder: (context, state) => switch (state) {
          DetailsLoading() => const Center(child: CircularProgressIndicator()),
          DetailsError(:final message) => MessageView(
              icon: Icons.cloud_off,
              message: message,
              actionLabel: 'Retry',
              onAction: () => context.read<DetailsCubit>().load(),
            ),
          DetailsLoaded(:final product) => _DetailsBody(product),
        },
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final d = product.dimensions;
    final images = product.images.isEmpty ? [product.thumbnail] : product.images;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Images: swipe horizontally.
        SizedBox(
          height: 260,
          child: PageView.builder(
            itemCount: images.length,
            itemBuilder: (_, i) => Image.network(
              images[i],
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.image_not_supported_outlined, size: 48)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.title, style: text.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '\$${product.price.toStringAsFixed(2)} · ★ ${product.rating.toStringAsFixed(1)}'
                '${product.brand != null ? ' · ${product.brand}' : ''}',
                style: text.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(product.description, style: text.bodyMedium),
              const SizedBox(height: 12),
              Text(
                'Dimensions: ${d.width} × ${d.height} × ${d.depth} cm',
                style: text.bodySmall,
              ),
              if (product.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [for (final tag in product.tags) Chip(label: Text(tag))],
                ),
              ],
              const SizedBox(height: 20),
              Text('Reviews (${product.reviews.length})', style: text.titleMedium),
            ],
          ),
        ),
        if (product.reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('No reviews yet.'),
          ),
        for (final review in product.reviews) _ReviewTile(review),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile(this.review);

  final Review review;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Row(
        children: [
          StarRating(review.rating),
          const SizedBox(width: 8),
          Expanded(child: Text(review.reviewerName, overflow: TextOverflow.ellipsis)),
          Text(_formatDate(review.date), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      subtitle: Text(review.comment),
    );
  }

  // yyyy-mm-dd without adding the intl package.
  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }
}