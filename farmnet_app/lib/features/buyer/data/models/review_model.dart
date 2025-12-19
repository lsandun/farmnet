class Review {
  final int id;
  final int orderId;
  final int reviewerId;
  final int revieweeId;
  final int rating;
  final String? comment;
  final String createdAt;
  final Map<String, dynamic>? reviewer;

  Review({
    required this.id,
    required this.orderId,
    required this.reviewerId,
    required this.revieweeId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.reviewer,
    this.images = const [],
    this.likesCount = 0,
    this.isLikedByMe = false,
    this.replyComment,
    this.replyDate,
  });

  final List<String> images;
  final int likesCount;
  final bool isLikedByMe;
  final String? replyComment;
  final String? replyDate;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      orderId: json['order_id'],
      reviewerId: json['reviewer_id'],
      revieweeId: json['reviewee_id'],
      rating: json['rating'],
      comment: json['comment'],
      createdAt: json['created_at'],
      reviewer: json['reviewer'],
      images: json['images'] != null 
        ? (json['images'] as List).map((i) => i['image_path'].toString()).toList() 
        : [],
      likesCount: json['likes_count'] ?? 0,
      isLikedByMe: json['is_liked_by_me'] ?? false,
      replyComment: json['reply_comment'],
      replyDate: json['reply_date'],
    );
  }
}

class FarmerReviewsResponse {
  final double averageRating;
  final int totalReviews;
  final List<Review> reviews;
  final Map<String, dynamic> ratingDistribution;

  FarmerReviewsResponse({
    required this.averageRating,
    required this.totalReviews,
    required this.reviews,
    required this.ratingDistribution,
  });

  factory FarmerReviewsResponse.fromJson(Map<String, dynamic> json) {
    return FarmerReviewsResponse(
      averageRating: double.tryParse(json['average_rating'].toString()) ?? 0.0,
      totalReviews: json['total_reviews'] ?? 0,
      reviews: (json['reviews'] as List).map((e) => Review.fromJson(e)).toList(),
      ratingDistribution: json['rating_distribution'] ?? {},
    );
  }
}
