class RatingModel {
  final int id;
  final int rating;
  final String? comment;

  RatingModel({required this.id, required this.rating, this.comment});

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: json['id'],
      rating: json['rating'] ?? 0,
      comment: json['comment'],
    );
  }
}
