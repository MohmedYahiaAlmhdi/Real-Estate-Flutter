import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../core/constants/api_constants.dart';

class ApartmentModel {
  final int id;
  final int ownerId;
  final String title;
  final String location;
  final String governorate;
  final String city;
  final double price;
  final double rating;
  final List<String> images;
  final bool isFeatured;
  final int rooms;
  final List<String> facilities;
  final String description;
  final String hostName;
  final String hostImage;
  final double latitude;
  final double longitude;

  bool isFavorite;

  String get mainImage {
    if (images.isNotEmpty) return images[0];
    return "https://via.placeholder.com/400x300?text=No+Image";
  }

  ApartmentModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.location,
    required this.governorate,
    required this.city,
    required this.price,
    required this.rating,
    required this.images,
    this.isFeatured = false,
    this.rooms = 1,
    this.facilities = const [],
    required this.description,
    required this.hostName,
    required this.hostImage,
    required this.latitude,
    required this.longitude,
    this.isFavorite = false,
  });

  factory ApartmentModel.fromJson(Map<String, dynamic> json) {
    bool isArabic = Get.locale?.languageCode == 'ar';

    String? getImageUrl(var path) {
      if (path == null || path.toString().isEmpty) return null;
      String strPath = path.toString();

      if (strPath.startsWith('http')) return strPath;

      String cleanPath = strPath.startsWith('/')
          ? strPath.substring(1)
          : strPath;

      if (!cleanPath.startsWith('storage/') && !cleanPath.contains('assets')) {
        cleanPath = 'storage/$cleanPath';
      }

      String finalUrl = "${ApiConstants.domain}/$cleanPath";

      // if (kIsWeb) {
      //   return "https://images1-focus-opensocial.googleusercontent.com/gadgets/proxy?container=focus&refresh=2592000&url=${Uri.encodeComponent(finalUrl)}";
      // }

      return finalUrl;
    }

    List<String> parsedImages = [];
    try {
      if (json['image'] != null) {
        String? mainUrl = getImageUrl(json['image']);
        if (mainUrl != null) parsedImages.add(mainUrl);
      }

      if (json['images'] != null && json['images'] is List) {
        for (var img in json['images']) {
          var path = (img is Map) ? img['path'] : img;
          String? url = getImageUrl(path);
          if (url != null) parsedImages.add(url);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Image parsing error: $e");
      }
    }

    if (parsedImages.isEmpty) {
      parsedImages.add("https://via.placeholder.com/400x300?text=No+Image");
    }

    List<String> parsedFacilities = [];
    try {
      if (json['facilities'] != null) {
        if (json['facilities'] is List) {
          parsedFacilities = List<String>.from(json['facilities']);
        } else if (json['facilities'] is String) {
          parsedFacilities = json['facilities']
              .toString()
              .split(',')
              .map((e) => e.trim())
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Facilities parsing error: $e");
      }
    }

    String ownerName = "مستخدم";
    String ownerImg = "";
    int parsedOwnerId = 0;

    try {
      if (json['owner'] != null && json['owner'] is Map) {
        parsedOwnerId = int.tryParse(json['owner']['id'].toString()) ?? 0;
        ownerName =
            "${json['owner']['first_name'] ?? ''} ${json['owner']['last_name'] ?? ''}"
                .trim();
        ownerImg =
            getImageUrl(
              json['owner']['profile_photo_path'] ?? json['owner']['image'],
            ) ??
            "";
      } else {
        parsedOwnerId = int.tryParse(json['owner_id'].toString()) ?? 0;
      }
    } catch (e) {
      if (kDebugMode) {
        print("Owner parsing error: $e");
      }
    }

    String getLocalizedText(var ar, var en, String fallback) {
      String arText = ar?.toString() ?? '';
      String enText = en?.toString() ?? '';

      if (isArabic) {
        return arText.isNotEmpty
            ? arText
            : (enText.isNotEmpty ? enText : fallback);
      }
      return enText.isNotEmpty
          ? enText
          : (arText.isNotEmpty ? arText : fallback);
    }

    return ApartmentModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      ownerId: parsedOwnerId,

      title: getLocalizedText(
        json['title_ar'],
        json['title_en'] ?? json['title'],
        'بدون عنوان',
      ),
      description: getLocalizedText(
        json['description_ar'],
        json['description_en'] ?? json['description'],
        'لا يوجد وصف',
      ),

      governorate: json['governorate']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      location: "${json['governorate'] ?? ''} - ${json['city'] ?? ''}",

      price: double.tryParse(json['price'].toString()) ?? 0.0,
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      rooms:
          int.tryParse(json['rooms_count'].toString()) ??
          int.tryParse(json['rooms'].toString()) ??
          1,

      images: parsedImages,
      facilities: parsedFacilities,

      hostName: ownerName,
      hostImage: ownerImg,

      isFeatured:
          json['is_featured'] == 1 ||
          json['is_featured'] == true ||
          json['is_featured'].toString() == 'true',

      latitude: double.tryParse(json['latitude'].toString()) ?? 33.5138,
      longitude: double.tryParse(json['longitude'].toString()) ?? 36.2765,

      isFavorite: json['is_favorited'] == true || json['is_favorited'] == 1,
    );
  }
}
