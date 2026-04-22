class Review {
  final String id;
  final String? clubId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  Review({
    required this.id,
    this.clubId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'],
        clubId: json['club_id'],
        rating: json['rating'],
        comment: json['comment'],
        createdAt: DateTime.parse(json['created_at']),
      );
}
