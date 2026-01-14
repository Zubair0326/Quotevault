import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/collection_model.dart';
import '../../../data/models/quote_model.dart';
import '../../../data/repositories/collection_repository.dart';

class CollectionsController extends GetxController {
  final CollectionRepository _collectionRepository = Get.put(CollectionRepository());

  final isLoading = false.obs;
  final collections = <Collection>[].obs;
  final selectedCollectionQuotes = <Quote>[].obs;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadCollections();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> loadCollections() async {
    isLoading.value = true;
    collections.value = await _collectionRepository.getCollections();
    isLoading.value = false;
  }

Future<void> createCollection() async {
  if (nameController.text.trim().isEmpty) {
    Get.snackbar(
      'Error',
      'Please enter a collection name',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return;
  }

  final collection = await _collectionRepository.createCollection(
    nameController.text.trim(),
    descriptionController.text.trim().isEmpty
        ? null
        : descriptionController.text.trim(),
  );

  if (collection != null) {
    // Insert at beginning so it's the first item
    collections.insert(0, collection);
    nameController.clear();
    descriptionController.clear();
    Get.snackbar(
      'Success',
      'Collection created',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}

  Future<void> deleteCollection(String collectionId) async {
  final success = await _collectionRepository.deleteCollection(collectionId);
  if (success) {
    collections.removeWhere((c) => c.id == collectionId);
    Get.snackbar(
      'Success',
      'Collection deleted',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}

  Future<void> loadCollectionQuotes(String collectionId) async {
    isLoading.value = true;
    selectedCollectionQuotes.value =
        await _collectionRepository.getCollectionQuotes(collectionId);
    isLoading.value = false;
  }

Future<void> addQuoteToCollection(String collectionId, Quote quote) async {
  try {
    final success = await _collectionRepository.addQuoteToCollection(
      collectionId,
      quote.id,
    );
    
    if (success) {
      // Update the collection count
      final collectionIndex = collections.indexWhere((c) => c.id == collectionId);
      if (collectionIndex != -1) {
        collections[collectionIndex].quoteCount++;
        collections.refresh();
      }
      
      Get.snackbar(
        'Success',
        'Quote added to collection',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  } catch (e) {
    Get.snackbar(
      'Error',
      'Failed to add quote to collection',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}

  Future<void> removeQuoteFromCollection(String collectionId, String quoteId) async {
    final success =
        await _collectionRepository.removeQuoteFromCollection(collectionId, quoteId);
    if (success) {
      selectedCollectionQuotes.removeWhere((q) => q.id == quoteId);
      Get.snackbar('Success', 'Quote removed from collection');
    }
  }

  Future<bool> updateCollection(
  String collectionId,
  String name,
  String? description,
) async {
  try {
    await _collectionRepository.updateCollection(collectionId, name, description);
    await loadCollections(); // Reload to get updated data
    Get.snackbar(
      'Success',
      'Collection updated',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
    return true;
  } catch (e) {
    Get.snackbar(
      'Error',
      'Failed to update collection',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return false;
  }
}
}