import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import '../controllers/share_controller.dart';
import '../../../data/models/quote_model.dart';

class QuoteCardGeneratorView extends StatelessWidget {
  QuoteCardGeneratorView({super.key});

  final controller = Get.put(ShareController());
  final Quote quote = Get.arguments['quote'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quote Card'),
        actions: [
          Obx(() => controller.isGenerating.value
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: controller.captureAndSave,
                )),
        ],
      ),
      body: Column(
        children: [
          // Style Selector
          SizedBox(
            height: 80,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(16),
              children: [
                _buildStyleOption('minimal', 'Minimal'),
                _buildStyleOption('gradient', 'Gradient'),
                _buildStyleOption('elegant', 'Elegant'),
              ],
            ),
          ),

          // Card Preview
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Screenshot(
                  controller: controller.screenshotController,
                  child: Obx(() => _buildCard(context)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleOption(String style, String label) {
    return Obx(() {
      final isSelected = controller.selectedStyle.value == style;
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (_) => controller.changeStyle(style),
        ),
      );
    });
  }

  Widget _buildCard(BuildContext context) {
    switch (controller.selectedStyle.value) {
      case 'gradient':
        return _buildGradientCard(context);
      case 'elegant':
        return _buildElegantCard(context);
      default:
        return _buildMinimalCard(context);
    }
  }

  Widget _buildMinimalCard(BuildContext context) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '"${quote.text}"',
            style: const TextStyle(
              fontSize: 24,
              height: 1.6,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            '— ${quote.author}',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientCard(BuildContext context) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '"${quote.text}"',
            style: const TextStyle(
              fontSize: 24,
              height: 1.6,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            '— ${quote.author}',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildElegantCard(BuildContext context) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a2e),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFd4af37), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.format_quote,
            color: Color(0xFFd4af37),
            size: 40,
          ),
          const SizedBox(height: 20),
          Text(
            quote.text,
            style: const TextStyle(
              fontSize: 22,
              height: 1.6,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            height: 2,
            width: 100,
            color: const Color(0xFFd4af37),
          ),
          const SizedBox(height: 16),
          Text(
            quote.author.toUpperCase(),
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFd4af37),
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}