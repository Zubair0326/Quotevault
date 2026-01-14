import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/quote_model.dart';
import '../../../data/repositories/quote_repository.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../services/storage_service.dart';
import '../../../core/utils/constants.dart';
import 'package:intl/intl.dart';

class HomeController extends GetxController {
  final QuoteRepository _quoteRepository = Get.find();
  final FavoriteRepository _favoriteRepository = Get.find();
  final StorageService _storage = Get.find();

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final quotes = <Quote>[].obs;
  final dailyQuote = Rxn<Quote>();
  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;
  final favoriteIds = <String>[].obs;

  final searchController = TextEditingController();
  final scrollController = ScrollController();

  int currentPage = 0;
  bool hasMore = true;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    loadInitialData();
  }

  @override
  void onClose() {
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      if (!isLoadingMore.value && hasMore) {
        loadMoreQuotes();
      }
    }
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    await Future.wait([
      loadDailyQuote(),
      loadFavoriteIds(),
      loadQuotes(refresh: true),
    ]);
    isLoading.value = false;
  }

  Future<void> loadDailyQuote() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final savedDate = _storage.getDailyQuoteDate();
    final savedQuoteId = _storage.getDailyQuoteId();

    if (savedDate == today && savedQuoteId != null) {
      // Load saved daily quote
      final allQuotes = await _quoteRepository.getQuotes(limit: 100);
      dailyQuote.value = allQuotes.firstWhereOrNull((q) => q.id == savedQuoteId);
    }

    if (dailyQuote.value == null) {
      // Get new daily quote
      final quote = await _quoteRepository.getDailyQuote();
      if (quote != null) {
        dailyQuote.value = quote;
        await _storage.setDailyQuote(quote.id, today);
      }
    }
  }

  Future<void> loadFavoriteIds() async {
    final ids = await _favoriteRepository.getFavoriteIds();
    favoriteIds.value = ids;
  }

  Future<void> loadQuotes({bool refresh = false}) async {
    if (refresh) {
      currentPage = 0;
      hasMore = true;
      quotes.clear();
    }

    final category = selectedCategory.value == 'All' ? null : selectedCategory.value;
    final search = searchQuery.value.isEmpty ? null : searchQuery.value;

    final newQuotes = await _quoteRepository.getQuotes(
      page: currentPage,
      limit: AppConstants.quotesPerPage,
      category: category,
      searchQuery: search,
    );

    if (newQuotes.length < AppConstants.quotesPerPage) {
      hasMore = false;
    }

    // Mark favorites
    for (var quote in newQuotes) {
      if (favoriteIds.contains(quote.id)) {
        quote.isFavorite = true;
      }
    }

    quotes.addAll(newQuotes);
    currentPage++;
  }

  Future<void> loadMoreQuotes() async {
    if (isLoadingMore.value || !hasMore) return;

    isLoadingMore.value = true;
    await loadQuotes();
    isLoadingMore.value = false;
  }

  @override
  Future<void> refresh() async {
    await loadQuotes(refresh: true);
  }

  void onCategorySelected(String category) {
    selectedCategory.value = category;
    loadQuotes(refresh: true);
  }

  void onSearch(String query) {
    searchQuery.value = query;
    loadQuotes(refresh: true);
  }

  Future<void> toggleFavorite(Quote quote) async {
    if (quote.isFavorite) {
      final success = await _favoriteRepository.removeFavorite(quote.id);
      if (success) {
        quote.isFavorite = false;
        favoriteIds.remove(quote.id);
        quotes.refresh();
      }
    } else {
      final success = await _favoriteRepository.addFavorite(quote.id);
      if (success) {
        quote.isFavorite = true;
        favoriteIds.add(quote.id);
        quotes.refresh();
      }
    }
  }
}