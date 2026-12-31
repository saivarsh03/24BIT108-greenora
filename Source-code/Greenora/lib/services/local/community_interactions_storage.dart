import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/community_post.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted snapshot of user-created posts, likes, and local comments.
class CommunityInteractionsSnapshot {
  const CommunityInteractionsSnapshot({
    this.userPosts = const [],
    this.likedPostIds = const {},
    this.commentsByPostId = const {},
  });

  final List<CommunityPost> userPosts;
  final Set<String> likedPostIds;
  final Map<String, List<PostComment>> commentsByPostId;
}

/// Abstraction for persisting posts, likes, and comments locally.
abstract class CommunityInteractionsStorage {
  Future<CommunityInteractionsSnapshot> load();

  Future<void> saveUserPosts(List<CommunityPost> posts);

  Future<void> saveLikedPostIds(Set<String> likedPostIds);

  Future<void> saveComments(Map<String, List<PostComment>> commentsByPostId);
}

/// Offline-first storage backed by Hive CE ([GreenoraLocalDb]), falling back
/// cleanly to `shared_preferences` when Hive boxes are not opened.
class SharedPreferencesCommunityStorage implements CommunityInteractionsStorage {
  const SharedPreferencesCommunityStorage({this.db});

  static const String userPostsKey = 'greenora_community_user_posts_v1';
  static const String likedPostsKey = 'greenora_community_liked_posts_v1';
  static const String commentsKey = 'greenora_community_comments_v1';

  final GreenoraLocalDb? db;

  @override
  Future<CommunityInteractionsSnapshot> load() async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        final rawPosts = activeDb.readJsonList(
              GreenoraLocalDb.communityBox,
              GreenoraLocalDb.keyUserPosts,
            ) ??
            const [];
        final posts = rawPosts
            .map(CommunityPost.fromJson)
            .where((p) => p.id.isNotEmpty)
            .toList();
        final likes = (activeDb.readStringList(
                  GreenoraLocalDb.communityBox,
                  GreenoraLocalDb.keyLikedPosts,
                ) ??
                const <String>[])
            .toSet();
        final rawComments = activeDb.readJsonMap(
          GreenoraLocalDb.communityBox,
          GreenoraLocalDb.keyCommentsByPost,
        );
        return CommunityInteractionsSnapshot(
          userPosts: posts,
          likedPostIds: likes,
          commentsByPostId: _decodeCommentsMap(rawComments),
        );
      }

      final prefs = await SharedPreferences.getInstance();
      final likedList = prefs.getStringList(likedPostsKey) ?? const <String>[];
      final rawPosts = prefs.getString(userPostsKey);
      final posts = <CommunityPost>[];
      if (rawPosts != null && rawPosts.isNotEmpty) {
        final decoded = jsonDecode(rawPosts);
        if (decoded is List) {
          posts.addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(CommunityPost.fromJson)
                .where((p) => p.id.isNotEmpty),
          );
        }
      }

      final rawComments = prefs.getString(commentsKey);
      Map<String, dynamic>? decodedComments;
      if (rawComments != null && rawComments.isNotEmpty) {
        final decoded = jsonDecode(rawComments);
        if (decoded is Map<String, dynamic>) {
          decodedComments = decoded;
        }
      }

      return CommunityInteractionsSnapshot(
        userPosts: posts,
        likedPostIds: likedList.toSet(),
        commentsByPostId: _decodeCommentsMap(decodedComments),
      );
    } catch (_) {
      return const CommunityInteractionsSnapshot();
    }
  }

  Map<String, List<PostComment>> _decodeCommentsMap(
    Map<String, dynamic>? decoded,
  ) {
    final parsedComments = <String, List<PostComment>>{};
    if (decoded == null) return parsedComments;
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
    return parsedComments;
  }

  @override
  Future<void> saveUserPosts(List<CommunityPost> posts) async {
    try {
      final payload = posts.map((post) => post.toJson()).toList();
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeJsonList(
          GreenoraLocalDb.communityBox,
          GreenoraLocalDb.keyUserPosts,
          payload,
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(userPostsKey, jsonEncode(payload));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }

  @override
  Future<void> saveLikedPostIds(Set<String> likedPostIds) async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeStringList(
          GreenoraLocalDb.communityBox,
          GreenoraLocalDb.keyLikedPosts,
          likedPostIds.toList(),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(likedPostsKey, likedPostIds.toList());
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }

  @override
  Future<void> saveComments(
    Map<String, List<PostComment>> commentsByPostId,
  ) async {
    try {
      final payload = <String, dynamic>{
        for (final entry in commentsByPostId.entries)
          if (entry.value.isNotEmpty)
            entry.key: entry.value.map((comment) => comment.toJson()).toList(),
      };
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeJsonMap(
          GreenoraLocalDb.communityBox,
          GreenoraLocalDb.keyCommentsByPost,
          payload,
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(commentsKey, jsonEncode(payload));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final communityInteractionsStorageProvider =
    Provider<CommunityInteractionsStorage>(
  (ref) => SharedPreferencesCommunityStorage(
    db: ref.watch(greenoraLocalDbProvider),
  ),
);
