import 'package:uni_pro_real_estate/data/models/rating_model.dart';

import '../../core/constants/api_constants.dart';
import 'apartment_model.dart';

class BookingModel {
  final int id;
  final int apartmentId;
  final String status;
  final String startDate;
  final String endDate;
  final double totalPrice;

  final ApartmentModel? apartment;

  final RatingModel? rating;

  final String? _fallbackTitle;
  final String? _fallbackImage;

  final String renterName;
  final String renterPhone;

  BookingModel({
    required this.id,
    required this.apartmentId,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    this.apartment,
    this.rating,
    String? fallbackTitle,
    String? fallbackImage,
    this.renterName = "مستخدم",
    this.renterPhone = "",
  }) : _fallbackTitle = fallbackTitle,
       _fallbackImage = fallbackImage;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final aptJson = json['apartment'];
    final userJson = json['renter'] ?? json['user'];

    return BookingModel(
      id: json['id'],
      apartmentId: int.tryParse(json['apartment_id'].toString()) ?? 0,
      status: json['status'] ?? 'pending',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,

      apartment: (aptJson != null && aptJson is Map<String, dynamic>)
          ? ApartmentModel.fromJson(aptJson)
          : null,

      rating: (json['rating'] != null && json['rating'] is Map<String, dynamic>)
          ? RatingModel.fromJson(json['rating'])
          : null,

      fallbackTitle:
          aptJson?['title'] ??
          aptJson?['title_ar'] ??
          aptJson?['title_en'] ??
          json['apartment_title'] ??
          "شقة غير متوفرة",

      fallbackImage:
          aptJson?['image'] ??
          aptJson?['main_image'] ??
          json['apartment_image'],

      renterName: userJson != null
          ? "${userJson['first_name'] ?? ''} ${userJson['last_name'] ?? ''}"
                .trim()
          : "مستخدم",

      renterPhone: userJson?['phone'] ?? "غير متوفر",
    );
  }


  String get title {
    if (apartment != null) return apartment!.title;
    return _fallbackTitle ?? "شقة محذوفة";
  }

  String get apartmentTitle => title;

  String get image {
    String? rawImage;

    if (apartment != null) {
      if (apartment!.images.isNotEmpty) {
        rawImage = apartment!.images.first;
      }
    }
    else {
      rawImage = _fallbackImage;
    }

    if (rawImage == null || rawImage.isEmpty) {
      return "https://via.placeholder.com/150";
    }

    if (rawImage.startsWith('http')) {
      return rawImage;
    }

    return "${ApiConstants.storageUrl}/$rawImage";
  }

  String get apartmentImage => image;

  String get dateRange => "$startDate  إلى  $endDate";

  String get formattedPrice => "${totalPrice.toInt()} ل.س";
}
