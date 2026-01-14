import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.put(AuthRepository());

  final isLoading = false.obs;
  final user = Rxn<UserModel>();

  final nameController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    user.value = await _authRepository.getUserProfile();
    if (user.value != null) {
      nameController.text = user.value!.name ?? '';
    }
    isLoading.value = false;
  }

  Future<void> updateProfile() async {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your name');
      return;
    }

    try {
      isLoading.value = true;
      await _authRepository.updateProfile(
        nameController.text.trim(),
        user.value?.avatarUrl,
      );
      await loadProfile();
      Get.snackbar('Success', 'Profile updated');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    final authController = Get.find<AuthController>();
    await authController.signOut();
  }
}