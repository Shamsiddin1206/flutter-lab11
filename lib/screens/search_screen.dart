import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/search_bloc.dart';
import '../data/product_api.dart';
import '../widgets/message_view.dart';
import '../widgets/product_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          // T15: temporarily use SearchBloc(c.read<ProductApi>(), debugDelayMs: 3000)
          create: (c) => SearchBloc(c.read<ProductApi>()),
          child: const SearchScreen(),
        ),
      ),
    );
  }

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => context.read<SearchBloc>().add(SearchSubmitted(_controller.text));

  void _clear() {
    _controller.clear();
    context.read<SearchBloc>().add(const SearchCleared());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search products',
            border: InputBorder.none,
          ),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          IconButton(tooltip: 'Clear', icon: const Icon(Icons.clear), onPressed: _clear),
        ],
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) => switch (state) {
          SearchIdle() => const MessageView(
              icon: Icons.search,
              message: 'Type a product name and press search.',
            ),
          SearchLoading() => const Center(child: CircularProgressIndicator()),
          SearchResults(:final products) => ListView.builder(
              itemCount: products.length,
              itemBuilder: (_, i) => ProductTile(products[i]),
            ),
          SearchEmpty(:final query) => MessageView(
              icon: Icons.search_off,
              message: 'No products match "$query".',
            ),
          SearchError(:final message) => MessageView(
              icon: Icons.cloud_off,
              message: message,
              actionLabel: 'Retry',
              onAction: _submit,
            ),
        },
      ),
    );
  }
}