import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/booking_model.dart';
import '../controllers/bookings_controller.dart';
import '../widgets/booking_item_card.dart';

class BookingsHistoryScreen extends StatelessWidget {
  const BookingsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingsController controller = Get.put(BookingsController());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "my_bookings".tr,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,

          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.secondary,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
            tabs: [
              Tab(text: "current".tr),
              Tab(text: "previous".tr),
              Tab(text: "cancelled".tr),
            ],
          ),
        ),

        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          return TabBarView(
            children: [
              _BookingsList(
                controller: controller,
                list: controller.currentBookings,
                isCurrent: true,
                emptyMsg: "no_active_bookings".tr,
              ),

              _BookingsList(
                controller: controller,
                list: controller.pastBookings,
                emptyMsg: "no_past_bookings".tr,
              ),

              _BookingsList(
                controller: controller,
                list: controller.cancelledBookings,
                emptyMsg: "no_cancelled_bookings".tr,
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final BookingsController controller;
  final RxList<BookingModel> list;
  final bool isCurrent;
  final String emptyMsg;

  const _BookingsList({
    required this.controller,
    required this.list,
    this.isCurrent = false,
    required this.emptyMsg,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await controller.fetchBookings();
      },
      child: Obx(() {
        if (list.isEmpty) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 70,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          emptyMsg,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }

        return ListView.builder(
          physics:
              const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          itemCount: list.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BookingItemCard(
                booking: list[index],
                isCurrent: isCurrent,
              ),
            );
          },
        );
      }),
    );
  }
}
