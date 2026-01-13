import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double borderRadius;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: Get.isDarkMode ? 0.3 : 0.05,
              ),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: Get.isDarkMode ? Colors.white10 : Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: child,
      ),
    );
  }
}

class EliteImage extends StatelessWidget {
  final String url;
  final double height;
  final double width;
  final double borderRadius;

  const EliteImage({
    super.key,
    required this.url,
    this.height = 200,
    this.width = double.infinity,
    this.borderRadius = 15,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Shimmer.fromColors(
            baseColor: Get.isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
            highlightColor: Get.isDarkMode
                ? Colors.grey[700]!
                : Colors.grey[100]!,
            child: Container(height: height, width: width, color: Colors.white),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            color: Get.isDarkMode ? const Color(0xFF2C2C2C) : Colors.grey[200],
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 40,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 5),
                Text(
                  "No Image",
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
