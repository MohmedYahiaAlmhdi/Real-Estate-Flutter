import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/neu_card.dart';
import '../../../../shared/widgets/neu_input.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../controllers/booking_controller.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingController controller = Get.find();

    return Scaffold(
      appBar: AppBar(title: Text("checkout_title".tr)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A237E), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 15,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Elite Pay",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Icon(Icons.wifi, color: Colors.white),
                    ],
                  ),
                  const Text(
                    "**** **** **** 4242",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      letterSpacing: 4,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "CARD HOLDER",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            "GUEST USER",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "EXPIRES",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            "12/30",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Text(
              "payment_details".tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            NeuInput(
              controller: controller.cardNumberCtrl,
              hint: "card_number".tr,
              icon: Icons.credit_card,
              type: TextInputType.number,
            ),
            const SizedBox(height: 15),
            NeuInput(
              controller: controller.holderNameCtrl,
              hint: "card_holder".tr,
              icon: Icons.person,
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: NeuInput(
                    controller: controller.expiryDateCtrl,
                    hint: "MM/YY",
                    icon: Icons.calendar_today,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: NeuInput(
                    controller: controller.cvvCtrl,
                    hint: "cvv".tr,
                    icon: Icons.lock_outline,
                    type: TextInputType.number,
                    isPassword: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            Text(
              "meeting_location".tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: controller.pickLocationOnMap,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: context.theme.cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.userLocation.value == null
                                  ? "select_location".tr
                                  : "selected_location".tr,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              controller.addressText.value,
                              style: TextStyle(
                                color: controller.userLocation.value == null
                                    ? Colors.grey
                                    : Colors.black87,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            NeuCard(
              child: Column(
                children: [
                  _RowSummary(
                    "stay_price".tr,
                    "${controller.totalPrice.value.toInt()} ل.س",
                  ),
                  _RowSummary(
                    "tax".tr,
                    "${controller.tax.value.toInt()}${'currency'.tr}",
                  ),
                  const Divider(),
                  _RowSummary(
                    "total_amount".tr,
                    "${controller.finalPrice.value.toInt()} ${'currency'.tr}",
                    isBold: true,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            Obx(
              () => PremiumButton(
                text:
                    "${'pay_now'.tr}(${controller.finalPrice.value.toInt()} ${'currency'.tr})",
                isLoading: controller.isProcessing.value,
                onPressed: controller.processBookingAndPayment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowSummary extends StatelessWidget {
  final String title, value;
  final bool isBold;
  final Color? color;
  const _RowSummary(this.title, this.value, {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isBold ? Colors.black : Colors.grey,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color ?? Colors.black,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
