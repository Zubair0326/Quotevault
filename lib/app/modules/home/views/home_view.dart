import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import 'widgets/quote_card.dart';
import 'widgets/daily_quote_banner.dart';
import 'widgets/category_chips.dart';
import '../../../routes/app_routes.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuoteVault'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Get.toNamed(AppRoutes.FAVORITES),
          ),
          IconButton(
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => Get.toNamed(AppRoutes.COLLECTIONS),
          ),
          IconButton(
            icon: const Icon(Icons.person_outlined),
            onPressed: () => Get.toNamed(AppRoutes.PROFILE),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: CustomScrollView(
            controller: controller.scrollController,
            slivers: [
              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: controller.searchController,
                    decoration: InputDecoration(
                      hintText: 'Search quotes...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: Obx(() =>
                          controller.searchQuery.value.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    controller.searchController.clear();
                                    controller.onSearch('');
                                  },
                                )
                              : const SizedBox()),
                    ),
                    onChanged: controller.onSearch,
                  ),
                ),
              ),

              // Daily Quote
              if (controller.dailyQuote.value != null)
                SliverToBoxAdapter(
                  child: DailyQuoteBanner(
                    quote: controller.dailyQuote.value!,
                  ),
                ),

              // Categories
              SliverToBoxAdapter(
                child: CategoryChips(
                  selectedCategory: controller.selectedCategory.value,
                  onCategorySelected: controller.onCategorySelected,
                ),
              ),

              // Quotes List
              Obx(() => SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index >= controller.quotes.length) {
                            return controller.isLoadingMore.value
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : const SizedBox();
                          }

                          final quote = controller.quotes[index];
                          return QuoteCard(
                            quote: quote,
                            onFavorite: () => controller.toggleFavorite(quote),
                          );
                        },
                        childCount: controller.quotes.length +
                            (controller.isLoadingMore.value ? 1 : 0),
                      ),
                    ),
                  )),
            ],
          ),
        );
      }),
    );
  }
}