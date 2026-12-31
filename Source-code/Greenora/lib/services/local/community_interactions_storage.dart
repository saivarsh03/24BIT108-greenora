import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/community_post.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted snapshot of user likes and locally authored comments.
class CommunityInteractionsSnapshot {
  const CommunityInteractionsSnapshot({
    this.likedPostIds = const {},
    this.commentsByPostId = const {},
  });

  final Set<String> likedPostIds;
  final Map<String, List<PostComment>> commentsByPostId;
}

/// Abstraction for persisting likes and comments locally.
abstract class CommunityInteractionsStorage {
  Future<CommunityInteractionsSnapshot> load();

  Future<void> saveLikedPostIds(Set<String> likedPostIds);

  Future<void> saveComments(Map<String, List<PostComment>> commentsByPostId);
}

/// `shared_preferences`-backed storage for likes and user comments.
class SharedPreferencesCommunityStorage implements CommunityInteractionsStorage {
  const SharedPreferencesCommunityStorage();

  static const String likedPostsKey = 'greenora_community_liked_posts_v1';
  static const String commentsKey = 'greenora_community_comments_v1';

  @override
  Future<CommunityInteractionsSnapshot> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final likedList = prefs.getStringList(likedPostsKey) ?? const <String>[];
      final rawComments = prefs.getString(commentsKey);

      final parsedComments = <String, List<PostComment>>{};
      if (rawComments != null && rawComments.isNotEmpty) {
        final decoded = jsonDecode(rawComments);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (value is List) {
              parsedComments[entry.key] = value
                  .whereType<Map<String, dynamic>>()
                  .map(PostComment.fromJson)
                  .where((comment) => comment.id.isNotEmpty)
                  .toList();
            }
          }
        }
      }

      return CommunityInteractionsSnapshot(
        likedPostIds: likedList.toSet(),
        commentsByPostId: parsedComments,
      );
    } catch (_) {
      // Recover safely from corrupted or unavailable local storage.
      return const CommunityInteractionsSnapshot();
    }
  }

  @override
  Future<void> saveLikedPostIds(Set<String> likedPostIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(likedPostsKey, likedPostIds.toList());
    } catch (_) {
      // Keep UI responsive even if storage write fails transiently.
    }
  }

  @override
  Future<void> saveComments(
    Map<String, List<PostComment>> commentsByPostId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = <String, List<Map<String, dynamic>>>{
        for (final entry in commentsByPostId.entries)
          if (entry.value.isNotEmpty)
            entry.key: entry.value.map((comment) => comment.toJson()).toList(),
      };
      await prefs.setString(commentsKey, jsonEncode(payload));
    } catch (_) {
      // Keep UI responsive even if storage write fails transiently.
    }
  }
}

final communityInteractionsStorageProvider =
    Provider<CommunityInteractionsStorage>(
  (ref) => const SharedPreferencesCommunityStorage(),
);
