import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../widgets/message_view.dart';
import '../widgets/product_tile.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            // Part 4: the search screen does not exist yet. In Part 5 replace this
            // with: onPressed: () => SearchScreen.open(context),
            // and add: import 'search_screen.dart';
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Search comes in Part 5')),
            ),
          ),
        ],
      ),
      // The widget only switches over the state. No http, no Map.
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => MessageView(
              icon: Icons.cloud_off,
              message: message,
              actionLabel: 'Retry',
              onAction: () => context.read<ProductsCubit>().load(),
            ),
          final ProductsLoaded loaded => _ProductList(loaded),
        },
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList(this.state);

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    final products = state.products;

    return RefreshIndicator(
      onRefresh: cubit.refresh, // pull down reloads the first page
      child: products.isEmpty
          // A ListView (not a plain Center) so pull-to-refresh still works.
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                MessageView(icon: Icons.inventory_2_outlined, message: 'No products yet.'),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              // One extra row for the "Load more" footer, only while hasMore.
              itemCount: products.length + (state.hasMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i < products.length) return ProductTile(products[i]);
                return _LoadMoreFooter(state: state, onPressed: cubit.loadMore);
              },
            ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.state, required this.onPressed});

  final ProductsLoaded state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: state.isLoadingMore
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.loadMoreError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        state.loadMoreError!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  OutlinedButton(
                    onPressed: onPressed,
                    child: Text('Load more (${state.products.length} of ${state.total})'),
                  ),
                ],
              ),
      ),
    );
  }
}