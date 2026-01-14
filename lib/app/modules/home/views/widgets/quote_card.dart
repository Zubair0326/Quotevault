import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../data/models/quote_model.dart';
import '../../../../routes/app_routes.dart';
import '../../../collections/controllers/collections_controller.dart';

class QuoteCard extends StatelessWidget {
  final Quote quote;
  final VoidCallback onFavorite;

  const QuoteCard({
    super.key,
    required this.quote,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quote Text
            Text(
              '"${quote.text}"',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 18,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 16),

            // Author and Category
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '— ${quote.author}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          quote.category,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Action Buttons
                IconButton(
                  icon: Icon(
                    quote.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: quote.isFavorite ? Colors.red : null,
                  ),
                  onPressed: onFavorite,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _showCollectionSheet(context),
                ),
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: _shareQuote,
                ),
                IconButton(
                  icon: const Icon(Icons.image_outlined),
                  onPressed: _createCard,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCollectionSheet(BuildContext context) {
    // Get or create collections controller
    CollectionsController collectionsController;
    
    if (Get.isRegistered<CollectionsController>()) {
      collectionsController = Get.find<CollectionsController>();
    } else {
      collectionsController = Get.put(CollectionsController());
    }

    // Load collections
    collectionsController.loadCollections();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add to Collection',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Create New Collection Button
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.add,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              title: const Text('Create New Collection'),
              subtitle: const Text('Make a new collection for this quote'),
              onTap: () {
                Get.back();
                _showCreateCollectionDialog(context, collectionsController);
              },
            ),
            
            const Divider(height: 32),
            
            // Existing Collections List
            Obx(() {
              if (collectionsController.isLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (collectionsController.collections.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'No collections yet. Create one above!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ),
                );
              }

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: collectionsController.collections.length,
                  itemBuilder: (context, index) {
                    final collection = collectionsController.collections[index];
                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.folder,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      title: Text(collection.name),
                      subtitle: Text('${collection.quoteCount} quotes'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () async {
                        Get.back();
                        await collectionsController.addQuoteToCollection(
                          collection.id,
                          quote,
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showCreateCollectionDialog(
    BuildContext context,
    CollectionsController controller,
  ) {
    controller.nameController.clear();
    controller.descriptionController.clear();

    Get.dialog(
      AlertDialog(
        title: const Text('Create Collection'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller.nameController,
              decoration: const InputDecoration(
                labelText: 'Collection Name',
                hintText: 'e.g., Morning Motivation',
                prefixIcon: Icon(Icons.folder),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'What\'s this collection about?',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.nameController.clear();
              controller.descriptionController.clear();
              Get.back();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.nameController.text.trim().isEmpty) {
                Get.snackbar(
                  'Error',
                  'Please enter a collection name',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              Get.back(); // Close dialog
              
              // Create collection
              await controller.createCollection();
              
              // Get the newly created collection
              if (controller.collections.isNotEmpty) {
                final newCollection = controller.collections.first;
                // Add quote to the new collection
                await controller.addQuoteToCollection(newCollection.id, quote);
              }
            },
            child: const Text('Create & Add'),
          ),
        ],
      ),
    );
  }

  void _shareQuote() {
    Share.share('${quote.text}\n\n— ${quote.author}');
  }

  void _createCard() {
    Get.toNamed(
      AppRoutes.QUOTE_CARD_GENERATOR,
      arguments: {'quote': quote},
    );
  }
}