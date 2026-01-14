import 'package:get/get.dart';
import '../../../data/models/quote_model.dart';
import '../../../data/repositories/favorite_repository.dart';

class FavoritesController extends GetxController {
  final FavoriteRepository _favoriteRepository = Get.find();

  final isLoading = false.obs;
  final favorites = <Quote>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    favorites.value = await _favoriteRepository.getFavorites();
    isLoading.value = false;
  }

  Future<void> removeFavorite(Quote quote) async {
    final success = await _favoriteRepository.removeFavorite(quote.id);
    if (success) {
      favorites.remove(quote);
    }
  }
}