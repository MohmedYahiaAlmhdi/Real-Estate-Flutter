import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/booking_model.dart';
import '../../rating/widgets/rating_dialog.dart';
import '../controllers/bookings_controller.dart';

class BookingItemCard extends StatelessWidget {
  final BookingModel booking;
  final bool isCurrent;

  const BookingItemCard({
    super.key,
    required this.booking,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final BookingsController controller = Get.find();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    booking.apartmentImage,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey[300],
                      child: const Icon(Icons.home, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.apartmentTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        booking.dateRange,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            booking.formattedPrice,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                booking.status,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getStatusText(booking.status).tr,
                              style: TextStyle(
                                color: _getStatusColor(booking.status),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (isCurrent &&
              booking.status != 'completed' &&
              booking.status != 'cancelled' &&
              booking.status != 'rejected') ...[
            const Divider(height: 1),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => controller.modifyBooking(booking.id),
                    icon: const Icon(
                      Icons.edit,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      "edit".tr,
                      style: const TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
                Container(width: 1, height: 30, color: Colors.grey[200]),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => controller.cancelBooking(booking.id),
                    icon: const Icon(Icons.cancel, size: 18, color: Colors.red),
                    label: Text(
                      "cancel".tr,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (booking.status.toLowerCase() == 'completed') ...[
            const Divider(height: 1),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
              ),
              child: TextButton.icon(
                onPressed: () {
                  Get.dialog(RatingDialog(bookingId: booking.id));
                },
                icon: const Icon(Icons.star_rate_rounded, color: Colors.amber),
                label: Text(
                  "rate_now".tr,
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'status_confirmed';
      case 'pending':
        return 'status_pending';
      case 'cancelled':
        return 'status_cancelled';
      case 'rejected':
        return 'status_rejected';
      case 'completed':
        return 'status_completed';
      default:
        return status;
    }
  }
}
