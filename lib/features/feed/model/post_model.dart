// lib/features/feed/model/post_model.dart
class PostModel {
  final String id;
  final String thumbUrl;
  final String mobileUrl;
  final String rawUrl;
  final int likeCount;
  final bool isLiked;

  PostModel({
    required this.id,
    required this.thumbUrl,
    required this.mobileUrl,
    required this.rawUrl,
    required this.likeCount,
    this.isLiked = false,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id']?.toString() ?? '',
      thumbUrl: json['media_thumb_url']?.toString() ?? '',
      mobileUrl: json['media_mobile_url']?.toString() ?? '',
      rawUrl: json['media_raw_url']?.toString() ?? '',
      likeCount: (json['like_count'] ?? 0).clamp(0, 999999),
      isLiked: json['is_liked'] == true,
    );
  }

  PostModel copyWith({
    bool? isLiked,
    int? likeCount,
  }) {
    return PostModel(
      id: id,
      thumbUrl: thumbUrl,
      mobileUrl: mobileUrl,
      rawUrl: rawUrl,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}