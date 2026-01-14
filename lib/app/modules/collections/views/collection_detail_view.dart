import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/collections_controller.dart';
import '../../home/views/widgets/quote_card.dart';
import '../../../data/models/collection_model.dart';

class CollectionDetailView extends GetView<CollectionsController> {
  const CollectionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final Collection collection = Get.arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text(collection.name),
      ),
      body: FutureBuilder(
        future: controller.loadCollectionQuotes(collection.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return Obx(() {
            if (controller.selectedCollectionQuotes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.folder_open_outlined,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No quotes yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add quotes from the home feed',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.selectedCollectionQuotes.length,
              itemBuilder: (context, index) {
                final quote = controller.selectedCollectionQuotes[index];
                return Dismissible(
                  key: Key(quote.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    return await Get.dialog<bool>(
                      AlertDialog(
                        title: const Text('Remove Quote'),
                        content: const Text(
                          'Remove this quote from the collection?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(result: false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Get.back(result: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text('Remove'),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (direction) {
                    controller.removeQuoteFromCollection(
                      collection.id,
                      quote.id,
                    );
                  },
                  child: QuoteCard(
                    quote: quote,
                    onFavorite: () {
                      // Toggle favorite if needed
                    },
                  ),
                );
              },
            );
          });
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, Collection collection) {
    controller.nameController.text = collection.name;
    controller.descriptionController.text = collection.description ?? '';

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Collection'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller.nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.folder),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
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
              await controller.updateCollection(
                collection.id,
                controller.nameController.text,
                controller.descriptionController.text.isEmpty
                    ? null
                    : controller.descriptionController.text,
              );
              Get.back();
              // Reload quotes
              await controller.loadCollectionQuotes(collection.id);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Collection collection) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Collection'),
        content: const Text(
          'Are you sure you want to delete this collection? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Go back to collections list
              controller.deleteCollection(collection.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
          }
          