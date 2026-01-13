import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _webUrl = 'http://192.168.1.17:8000';

  static const String _mobileUrl = 'http://192.168.1.17:8000';

  static String get domain => kIsWeb ? _webUrl : _mobileUrl;

  static String get baseUrl => '$domain/api';

  static String get storageUrl => '$domain/storage';

  static String get login => "$baseUrl/login";
  static String get register => "$baseUrl/register";
  static String get logout => "$baseUrl/logout";
  static String get user => "$baseUrl/user";
  static String get updateProfile => "$baseUrl/user/update";

  static String get sendOtp => "$baseUrl/otp/send";
  static String get verifyOtp => "$baseUrl/otp/verify";

  static String get updateFcmToken => "$baseUrl/update-fcm-token";

  static String get searchApartments => "$baseUrl/apartments/search";

  static String get addApartment => "$baseUrl/apartments";
  static String get ownerProperties => "$baseUrl/owner/properties";

  static String deleteApartment(int id) => "$baseUrl/apartments/$id";

  static String get createBooking => "$baseUrl/bookings";
  static String get myBookings => "$baseUrl/my-bookings";
  static String updateBooking(int id) => "$baseUrl/bookings/$id";
  static String cancelBooking(int id) => "$baseUrl/bookings/$id";

  static String get ownerBookings => "$baseUrl/owner/bookings";
  static String updateBookingStatus(int id) => "$baseUrl/bookings/$id/status";

  static String get adminAllUsers => "$baseUrl/admin/users";
  static String get adminPendingOwners => "$baseUrl/admin/owners/pending";
  static String get adminPendingRenters => "$baseUrl/admin/renters/pending";

  static String approveOwner(int id) => "$baseUrl/admin/owners/$id/approve";
  static String rejectOwner(int id) => "$baseUrl/admin/owners/$id/reject";
  static String approveRenter(int id) => "$baseUrl/admin/renters/$id/approve";
  static String rejectRenter(int id) => "$baseUrl/admin/renters/$id/reject";

  static String get adminAllApartments => "$baseUrl/admin/apartments";
  static String get adminPendingApartments =>
      "$baseUrl/admin/apartments/pending";
  static String get adminAllBookings => "$baseUrl/admin/bookings";

  static String adminApproveApartment(int id) =>
      "$baseUrl/admin/apartments/$id/approve";
  static String adminRejectApartment(int id) =>
      "$baseUrl/admin/apartments/$id/reject";

  static String deleteUser(int id) => "$baseUrl/admin/users/$id";

  static String get toggleFavorite => "$baseUrl/favorites/toggle";
  static String get getFavorites => "$baseUrl/favorites";

  static String get addRating => "$baseUrl/ratings";

  static String get processPayment => "$baseUrl/payment/process";

  static String get sendMessage => "$baseUrl/chat/send";
  static String get getConversations => "$baseUrl/chat/conversations";
  static String getMessages(int userId) => "$baseUrl/chat/messages/$userId";
}
