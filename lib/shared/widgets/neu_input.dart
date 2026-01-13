import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';

class NeuInput extends StatelessWidget {
  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final TextInputType type;
  final bool isPassword;
  final int maxLines;

  const NeuInput({
    super.key,
    required this.hint,
    required this.icon,
    this.controller,
    this.type = TextInputType.text,
    this.isPassword = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: Get.isDarkMode ? 0.3 : 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Get.isDarkMode
              ? Colors.white10
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 4 : 0),
            child: Icon(
              icon,
              color: Get.isDarkMode ? AppColors.secondary : AppColors.primary,
              size: 22,
            ),
          ),

          const SizedBox(width: 15),
          Expanded(
            child: TextField(
              controller: controller,

              keyboardType: (maxLines > 1 && type == TextInputType.text)
                  ? TextInputType.multiline
                  : type,

              obscureText: isPassword,
              maxLines: maxLines,

              textInputAction: maxLines > 1
                  ? TextInputAction.newline
                  : TextInputAction.next,

              style: TextStyle(
                color: context.theme.textTheme.bodyLarge?.color,
                fontWeight: FontWeight.bold,
                height: 1.5,
              ),

              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                  fontFamily: 'Cairo',
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
