import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/booking_model.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../controllers/bookings_controller.dart';

class ModifyBookingScreen extends StatefulWidget {
  const ModifyBookingScreen({super.key});

  @override
  State<ModifyBookingScreen> createState() => _ModifyBookingScreenState();
}

class _ModifyBookingScreenState extends State<ModifyBookingScreen> {
  final BookingsController controller = Get.find();

  late BookingModel booking;
  DateTimeRange? newRange;

  @override
  void initState() {
    super.initState();
    booking = Get.arguments as BookingModel;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("modify_booking_title".tr), centerTitle: true),

      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 40,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${"modify_booking_for".tr}: ${booking.apartmentTitle}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      "${"current_price".tr}: ${booking.formattedPrice}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 30),

                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        title: Text(
                          "new_dates".tr,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            newRange == null
                                ? booking.dateRange
                                : "${DateFormat('yyyy-MM-dd').format(newRange!.start)}   ${"to".tr}   ${DateFormat('yyyy-MM-dd').format(newRange!.end)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        trailing: const Icon(
                          Icons.calendar_month,
                          color: AppColors.primary,
                        ),
                        onTap: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.light().copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: AppColors.primary,
                                    onPrimary: Colors.white,
                                    onSurface: Colors.black,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );

                          if (picked != null) {
                            setState(() => newRange = picked);
                          }
                        },
                      ),
                    ),

                    const Spacer(),

                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        child: PremiumButton(
                          text: "save_changes".tr,
                          isLoading: controller.isLoading.value,
                          onPressed: () {
                            if (newRange != null) {
                              controller.updateBookingDate(
                                booking.id,
                                newRange!,
                              );
                            } else {
                              Get.snackbar(
                                "alert".tr,
                                "no_date_selected".tr,
                                backgroundColor: Colors.amber,
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
