import '../../core/constants/api_constants.dart';

class UserModel {
  int? id;
  String? firstName;
  String? lastName;
  String? phone;
  String? email;
  String? emailVerifiedAt;
  String? dateOfBirth;
  String? role;
  String? status;
  String? profilePhotoUrl;
  String? idPhotoUrl;
  String? idPhoto2Url;
  String? fcmToken;

  UserModel({
    this.id,
    this.firstName,
    this.lastName,
    this.phone,
    this.email,
    this.emailVerifiedAt,
    this.dateOfBirth,
    this.role,
    this.status,
    this.profilePhotoUrl,
    this.idPhotoUrl,
    this.idPhoto2Url,
    this.fcmToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    String? getImageUrl(String? path) {
      if (path == null || path.isEmpty) return null;

      String cleanPath = path;

      if (cleanPath.startsWith('http')) {
        if (cleanPath.contains('storage/')) {
          cleanPath = cleanPath.substring(cleanPath.indexOf('storage/'));
        } else {
          List<String> parts = cleanPath.split('/');
          if (parts.length > 2) {
            cleanPath = "${parts[parts.length - 2]}/${parts.last}";
          }
        }
      }

      if (cleanPath.startsWith('/')) {
        cleanPath = cleanPath.substring(1);
      }

      if (!cleanPath.startsWith('storage/') && !cleanPath.contains('assets')) {
        cleanPath = 'storage/$cleanPath';
      }

      return "${ApiConstants.domain}/$cleanPath";
    }

    return UserModel(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      phone: json['phone'],
      email: json['email'],
      emailVerifiedAt: json['email_verified_at'],
      dateOfBirth: json['date_of_birth'],
      role: json['role'],
      status: json['status'] ?? 'pending',

      profilePhotoUrl: getImageUrl(
        json['profile_photo'] ?? json['profile_photo_url'],
      ),
      idPhotoUrl: getImageUrl(json['id_photo'] ?? json['id_photo_url']),
      idPhoto2Url: getImageUrl(json['id_photo2'] ?? json['id_photo2_url']),

      fcmToken: json['fcm_token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'email': email,
      'email_verified_at': emailVerifiedAt,
      'date_of_birth': dateOfBirth,
      'role': role,
      'status': status,

      'profile_photo': profilePhotoUrl,
      'id_photo': idPhotoUrl,
      'id_photo2': idPhoto2Url,

      'fcm_token': fcmToken,
    };
  }

  String get name => "$firstName $lastName";
  bool get isEmailVerified => emailVerifiedAt != null;
  bool get isApproved => status == 'active' || status == 'approved';
}
