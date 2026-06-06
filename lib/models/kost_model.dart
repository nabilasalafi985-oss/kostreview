import 'review_model.dart';

class KostImageModel {
  final int id;
  final int kostId;
  final String image;

  KostImageModel({required this.id, required this.kostId, required this.image});

  factory KostImageModel.fromJson(Map<String, dynamic> json) {
    return KostImageModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      kostId: int.tryParse(json['kost_id'].toString()) ?? 0,
      image: json['image']?.toString() ?? '',
    );
  }
}

class FacilityModel {
  final int id;
  final String name;
  final String? icon;

  FacilityModel({required this.id, required this.name, this.icon});

  factory FacilityModel.fromJson(Map<String, dynamic> json) {
    return FacilityModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString(),
    );
  }
}

class KostOwnerModel {
  final int id;
  final String name;
  final String? phone;

  KostOwnerModel({required this.id, required this.name, this.phone});

  factory KostOwnerModel.fromJson(Map<String, dynamic> json) {
    return KostOwnerModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString(),
    );
  }
}

class KostModel {
  final int id;
  final int ownerId;
  final String name;
  final String address;
  final String city;
  final int price;
  final String? description;
  final String? rules;
  final String status;
  final double ratingAverage;
  final int reviewsCount;
  final KostOwnerModel? owner;
  final List<KostImageModel> images;
  final List<FacilityModel> facilities;
  final List<ReviewModel> reviews;

  KostModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.city,
    required this.price,
    this.description,
    this.rules,
    required this.status,
    required this.ratingAverage,
    required this.reviewsCount,
    this.owner,
    required this.images,
    required this.facilities,
    required this.reviews,
  });

  factory KostModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final rawFacilities = json['facilities'];
    final rawReviews = json['reviews'];
    final rawRating = json['reviews_avg_rating'];

    return KostModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      ownerId: int.tryParse(json['owner_id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      price: int.tryParse(json['price'].toString()) ?? 0,
      description: json['description']?.toString(),
      rules: json['rules']?.toString(),
      status: json['status']?.toString() ?? 'available',
      ratingAverage: rawRating == null
          ? 0
          : double.tryParse(rawRating.toString()) ?? 0,
      reviewsCount: int.tryParse(json['reviews_count'].toString()) ?? 0,
      owner: json['owner'] == null
          ? null
          : KostOwnerModel.fromJson(
              Map<String, dynamic>.from(json['owner'] as Map),
            ),
      images: rawImages is List
          ? rawImages
                .map(
                  (item) => KostImageModel.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList()
          : [],
      facilities: rawFacilities is List
          ? rawFacilities
                .map(
                  (item) => FacilityModel.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList()
          : [],
      reviews: rawReviews is List
          ? rawReviews
                .map(
                  (item) => ReviewModel.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList()
          : [],
    );
  }
}
