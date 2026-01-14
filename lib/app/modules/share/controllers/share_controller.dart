import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

class ShareController extends GetxController {
  final ScreenshotController screenshotController = ScreenshotController();

  final selectedStyle = 'minimal'.obs;
  final isGenerating = false.obs;

  Future<void> captureAndSave() async {
    try {
      isGenerating.value = true;

      final image = await screenshotController.capture();
      if (image != null) {
        final result = await ImageGallerySaver.saveImage(
          Uint8List.fromList(image),
          quality: 100,
          name: 'quote_${DateTime.now().millisecondsSinceEpoch}',
        );

        if (result['isSuccess']) {
          Get.snackbar(
            'Success',
            'Quote card saved to gallery',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isGenerating.value = false;
    }
  }

  void changeStyle(String style) {
    selectedStyle.value = style;
  }
}