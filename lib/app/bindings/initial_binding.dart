import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/quote_repository.dart';
import '../data/repositories/favorite_repository.dart';
import '../data/repositories/collection_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Repositories
    Get.lazyPut(() => AuthRepository());
    Get.lazyPut(() => QuoteRepository());
    Get.lazyPut(() => FavoriteRepository());
    Get.lazyPut(() => CollectionRepository());
  }
}