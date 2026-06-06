class ReviewUserModel {
  final int id;
  final String name;

  ReviewUserModel({required this.id, required this.name});

  factory ReviewUserModel.fromJson(Map<String, dynamic> json) {
    return ReviewUserModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}

class ReviewModel {
  final int id;
  final int kostId;
  final int userId;
  final int rating;
  final int? wifiRating;
  final int? securityRating;
  final int? cleanlinessRating;
  final String comment;
  final String? createdAt;
  final ReviewUserModel? user;

  ReviewModel({
    required this.id,
    required this.kostId,
    required this.userId,
    required this.rating,
    this.wifiRating,
    this.securityRating,
    this.cleanlinessRating,
    required this.comment,
    this.createdAt,
    this.user,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      kostId: int.tryParse(json['kost_id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      rating: int.tryParse(json['rating'].toString()) ?? 0,
      wifiRating: json['wifi_rating'] == null
          ? null
          : int.tryParse(json['wifi_rating'].toString()),
      securityRating: json['security_rating'] == null
          ? null
          : int.tryParse(json['security_rating'].toString()),
      cleanlinessRating: json['cleanliness_rating'] == null
          ? null
          : int.tryParse(json['cleanliness_rating'].toString()),
      comment: json['comment']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      user: json['user'] == null
          ? null
          : ReviewUserModel.fromJson(
              Map<String, dynamic>.from(json['user'] as Map),
            ),
    );
  }
}
