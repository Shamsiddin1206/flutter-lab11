import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'products_state.dart';

export 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api, {this.pageSize = 20}) : super(const ProductsLoading());

  final ProductApi _api;
  final int pageSize;

  Future<void> load() async {
    emit(const ProductsLoading());
    await _loadFirstPage();
  }

  Future<void> refresh() => _loadFirstPage();

  Future<void> _loadFirstPage() async {
    try {
      final page = await _api.getProducts(limit: pageSize);
      if (isClosed) return;
      emit(ProductsLoaded(page.products, total: page.total));
    } on ApiException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsLoaded || !current.hasMore || current.isLoadingMore) return;

    emit(ProductsLoaded(current.products, total: current.total, isLoadingMore: true));
    try {
      final page = await _api.getProducts(limit: pageSize, skip: current.products.length);
      if (isClosed) return;
      emit(ProductsLoaded([...current.products, ...page.products], total: page.total));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(ProductsLoaded(current.products, total: current.total, loadMoreError: e.message));
    }
  }
}