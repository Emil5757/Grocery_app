import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/local_storage.dart';
import '../../data/pack_data.dart';
import '../../data/product_data.dart';
import '../../models/product_model.dart';

/// "My Favorite List", newest first. The heart on Product Details and Pack
/// Details toggles it and the Save tab lists it. Saved on the device (by
/// product id); a fresh install starts with `ProductData.favorites`.
class FavoritesCubit extends Cubit<List<ProductModel>> {
  FavoritesCubit() : super(_load());

  static List<ProductModel> _load() {
    final ids = LocalStorage.getStringList(LocalStorage.favorites);
    if (ids == null) return List.unmodifiable(ProductData.favorites);
    final byId = {
      for (final p in ProductData.all) p.id: p,
      for (final pack in [...PackData.homePacks, ...PackData.popular]) pack.asProduct.id: pack.asProduct,
    };
    return List.unmodifiable([for (final id in ids) ?byId[id]]);
  }

  bool isFavorite(ProductModel product) => state.contains(product);

  /// Like / unlike. A newly liked product goes to the top of the list.
  void toggle(ProductModel product) =>
      _emit(isFavorite(product) ? state.where((p) => p != product).toList() : [product, ...state]);

  void remove(ProductModel product) => _emit(state.where((p) => p != product).toList());

  void _emit(List<ProductModel> list) {
    emit(List.unmodifiable(list));
    LocalStorage.setStringList(LocalStorage.favorites, [for (final p in list) p.id]);
  }
}
