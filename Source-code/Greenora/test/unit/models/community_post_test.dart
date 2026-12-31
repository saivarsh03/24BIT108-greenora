import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/models/community_post.dart';

final _sampleImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  group('PostComment serialization', () {
    test('round-trips JSON cleanly including optional avatar and isLocal', () {
      const comment = PostComment(
        id: 'c_100',
        authorName: 'Maya Lin',
        authorInitials: 'ML',
        text: 'Try terracotta saucers to catch excess water.',
        dateLabel: '5m ago',
        avatarAsset: 'assets/images/flowers.jpg',
        isLocal: true,
      );

      final decoded = PostComment.fromJson(comment.toJson());
      expect(decoded.id, comment.id);
      expect(decoded.authorName, comment.authorName);
      expect(decoded.authorInitials, comment.authorInitials);
      expect(decoded.text, comment.text);
      expect(decoded.avatarAsset, comment.avatarAsset);
      expect(decoded.isLocal, isTrue);
    });

    test('applies safe defaults for missing fields', () {
      final decoded = PostComment.fromJson(const {});
      expect(decoded.id, isEmpty);
      expect(decoded.authorName, 'Greenora Grower');
      expect(decoded.authorInitials, 'GG');
      expect(decoded.dateLabel, 'Just now');
      expect(decoded.isLocal, isTrue);
    });
  });

  group('CommunityPost serialization', () {
    test('round-trips post metadata, comments, and base64 image bytes', () {
      final post = CommunityPost(
        id: 'post_99',
        authorName: 'Elena Brooks',
        authorRole: 'Garden Host',
        authorInitials: 'EB',
        dateLabel: 'Dec 31',
        category: CommunityPostCategory.harvest,
        title: 'Fresh Radish Harvest',
        body: 'Crisp radishes ready for sharing.',
        likeCount: 12,
        comments: const [
          PostComment(
            id: 'c_1',
            authorName: 'David Kim',
            authorInitials: 'DK',
            text: 'Save a bunch for Saturday!',
            dateLabel: '2m ago',
          ),
        ],
        imageBytes: _sampleImage,
        isUserCreated: true,
      );

      final decoded = CommunityPost.fromJson(post.toJson());
      expect(decoded.id, post.id);
      expect(decoded.category, CommunityPostCategory.harvest);
      expect(decoded.likeCount, 12);
      expect(decoded.comments.length, 1);
      expect(decoded.imageBytes, equals(_sampleImage));
      expect(decoded.isUserCreated, isTrue);
    });

    test('recovers cleanly from unknown category and corrupt base64 image', () {
      final decoded = CommunityPost.fromJson({
        'id': 'post_bad',
        'category': 'unknown_category',
        'imageBase64': '%%%not-valid-base64%%%',
        'title': 'Recovered Post',
      });

      expect(decoded.category, CommunityPostCategory.tips);
      expect(decoded.imageBytes, isNull);
      expect(decoded.title, 'Recovered Post');
    });
  });
}
