import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Categories for filtering the Greenora community feed.
enum CommunityPostCategory {
  announcement('Announcement'),
  swap('Swap'),
  harvest('Harvest'),
  tips('Tips'),
  planting('Planting');

  const CommunityPostCategory(this.label);

  final String label;
}

/// Immutable comment attached to a [CommunityPost].
@immutable
class PostComment {
  const PostComment({
    required this.id,
    required this.authorName,
    required this.authorInitials,
    required this.text,
    required this.dateLabel,
    this.avatarAsset,
    this.isLocal = false,
  });

  final String id;
  final String authorName;
  final String authorInitials;
  final String text;
  final String dateLabel;
  final String? avatarAsset;

  /// True for comments authored locally on this device (enables deletion).
  final bool isLocal;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'authorInitials': authorInitials,
      'text': text,
      'dateLabel': dateLabel,
      if (avatarAsset != null) 'avatarAsset': avatarAsset,
      'isLocal': isLocal,
    };
  }

  factory PostComment.fromJson(Map<String, dynamic> json) {
    return PostComment(
      id: (json['id'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Greenora Grower',
      authorInitials: (json['authorInitials'] as String?) ?? 'GG',
      text: (json['text'] as String?) ?? '',
      dateLabel: (json['dateLabel'] as String?) ?? 'Just now',
      avatarAsset: json['avatarAsset'] as String?,
      isLocal: (json['isLocal'] as bool?) ?? true,
    );
  }
}

/// Immutable gardening post or announcement displayed in the community feed.
@immutable
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.authorInitials,
    required this.dateLabel,
    required this.category,
    required this.title,
    required this.body,
    required this.likeCount,
    required this.comments,
    this.authorAvatarAsset,
    this.imageAsset,
    this.imageBytes,
    this.imageSemanticLabel,
    this.isAnnouncement = false,
    this.isUserCreated = false,
  });

  final String id;
  final String authorName;
  final String authorRole;
  final String authorInitials;
  final String dateLabel;
  final CommunityPostCategory category;
  final String title;
  final String body;
  final int likeCount;
  final List<PostComment> comments;
  final String? authorAvatarAsset;
  final String? imageAsset;

  /// Raw image bytes for device-selected photos (cross-platform Web + native).
  final Uint8List? imageBytes;

  final String? imageSemanticLabel;
  final bool isAnnouncement;

  /// True for posts authored by the user locally (persisted in local DB).
  final bool isUserCreated;

  CommunityPost copyWith({
    int? likeCount,
    List<PostComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      authorName: authorName,
      authorRole: authorRole,
      authorInitials: authorInitials,
      dateLabel: dateLabel,
      category: category,
      title: title,
      body: body,
      likeCount: likeCount ?? this.likeCount,
      comments: comments ?? this.comments,
      authorAvatarAsset: authorAvatarAsset,
      imageAsset: imageAsset,
      imageBytes: imageBytes,
      imageSemanticLabel: imageSemanticLabel,
      isAnnouncement: isAnnouncement,
      isUserCreated: isUserCreated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'authorRole': authorRole,
      'authorInitials': authorInitials,
      'dateLabel': dateLabel,
      'category': category.name,
      'title': title,
      'body': body,
      'likeCount': likeCount,
      'comments': comments.map((c) => c.toJson()).toList(),
      if (authorAvatarAsset != null) 'authorAvatarAsset': authorAvatarAsset,
      if (imageAsset != null) 'imageAsset': imageAsset,
      if (imageBytes != null) 'imageBase64': base64Encode(imageBytes!),
      if (imageSemanticLabel != null) 'imageSemanticLabel': imageSemanticLabel,
      'isAnnouncement': isAnnouncement,
      'isUserCreated': isUserCreated,
    };
  }

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    final category = CommunityPostCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => CommunityPostCategory.tips,
    );

    Uint8List? bytes;
    final rawImage = json['imageBase64'] as String?;
    if (rawImage != null && rawImage.isNotEmpty) {
      try {
        bytes = base64Decode(rawImage);
      } catch (_) {
        bytes = null;
      }
    }

    final rawComments = json['comments'];
    final comments = rawComments is List
        ? rawComments
            .whereType<Map<String, dynamic>>()
            .map(PostComment.fromJson)
            .toList()
        : const <PostComment>[];

    return CommunityPost(
      id: (json['id'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Greenora Grower',
      authorRole: (json['authorRole'] as String?) ?? 'Community Member',
      authorInitials: (json['authorInitials'] as String?) ?? 'GG',
      dateLabel: (json['dateLabel'] as String?) ?? 'Just now',
      category: category,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      likeCount: (json['likeCount'] as int?) ?? 0,
      comments: comments,
      authorAvatarAsset: json['authorAvatarAsset'] as String?,
      imageAsset: json['imageAsset'] as String?,
      imageBytes: bytes,
      imageSemanticLabel: json['imageSemanticLabel'] as String?,
      isAnnouncement: (json['isAnnouncement'] as bool?) ?? false,
      isUserCreated: (json['isUserCreated'] as bool?) ?? true,
    );
  }
}
