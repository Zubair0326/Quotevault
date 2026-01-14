import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../core/utils/constants.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _buildSection(
            context,
            'Appearance',
            [
              _buildThemeModeOption(context),
              _buildAccentColorOption(context),
              _buildFontSizeOption(context),
            ],
          ),
          _buildSection(
            context,
            'Notifications',
            [
              _buildNotificationTimeOption(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
          ),
        ),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildThemeModeOption(BuildContext context) {
    return Obx(() => ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: const Text('Theme'),
          subtitle: Text(_getThemeModeText(controller.selectedThemeMode.value)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showThemeModeDialog(context),
        ));
  }

  Widget _buildAccentColorOption(BuildContext context) {
    return Obx(() => ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: const Text('Accent Color'),
          subtitle: Text(controller.selectedAccentColor.value.capitalize!),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: AppConstants.accentColors.map((color) {
              return GestureDetector(
                onTap: () => controller.changeAccentColor(color),
                child: Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    color: _getColorFromName(color),
                    shape: BoxShape.circle,
                    border: controller.selectedAccentColor.value == color
                        ? Border.all(color: Colors.white, width: 3)
                        : null,
                  ),
                  child: controller.selectedAccentColor.value == color
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              );
            }).toList(),
          ),
        ));
  }

  Widget _buildFontSizeOption(BuildContext context) {
    return Obx(() => ListTile(
          leading: const Icon(Icons.text_fields),
          title: const Text('Font Size'),
          subtitle: Text(controller.selectedFontSize.value.capitalize!),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showFontSizeDialog(context),
        ));
  }

  Widget _buildNotificationTimeOption(BuildContext context) {
    return Obx(() => ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Daily Quote Notification'),
          subtitle: Text(
            '${controller.notificationTime.value.hour.toString().padLeft(2, '0')}:${controller.notificationTime.value.minute.toString().padLeft(2, '0')}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => controller.pickNotificationTime(context),
        ));
  }

  void _showThemeModeDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('System'),
              value: ThemeMode.system,
              groupValue: controller.selectedThemeMode.value,
              onChanged: (value) {
                if (value != null) {
                  controller.changeThemeMode(value);
                  Get.back();
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: controller.selectedThemeMode.value,
              onChanged: (value) {
                if (value != null) {
                  controller.changeThemeMode(value);
                  Get.back();
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: controller.selectedThemeMode.value,
              onChanged: (value) {
                if (value != null) {
                  controller.changeThemeMode(value);
                  Get.back();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Font Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['small', 'medium', 'large'].map((size) {
            return RadioListTile<String>(
              title: Text(size.capitalize!),
              value: size,
              groupValue: controller.selectedFontSize.value,
              onChanged: (value) {
                if (value != null) {
                  controller.changeFontSize(value);
                  Get.back();
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      default:
        return 'System';
    }
  }

  Color _getColorFromName(String name) {
    switch (name) {
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'pink':
        return Colors.pink;
      default:
        return Colors.blue;
    }
  }
}