import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Immutable user profile model persisted locally via `shared_preferences`.
@immutable
class UserProfile {
  const UserProfile({
    this.displayName = 'Greenora Grower',
    this.bio = 'Growing a calmer, greener home.',
    this.location = 'Portland, OR',
    this.gardenStyle = 'Terracotta & Organic Herbs',
    this.avatarBytes,
  });

  final String displayName;
  final String bio;
  final String location;
  final String gardenStyle;
  final Uint8List? avatarBytes;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? displayName,
    String? bio,
    String? location,
    String? gardenStyle,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      gardenStyle: gardenStyle ?? this.gardenStyle,
      avatarBytes: clearAvatar ? null : (avatarBytes ?? this.avatarBytes),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'bio': bio,
      'location': location,
      'gardenStyle': gardenStyle,
      if (avatarBytes != null) 'avatarBase64': base64Encode(avatarBytes!),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    Uint8List? decodedBytes;
    final rawAvatar = json['avatarBase64'] as String?;
    if (rawAvatar != null && rawAvatar.isNotEmpty) {
      try {
        decodedBytes = base64Decode(rawAvatar);
      } catch (_) {
        decodedBytes = null;
      }
    }

    return UserProfile(
      displayName: (json['displayName'] as String?)?.trim().isNotEmpty == true
          ? (json['displayName'] as String).trim()
          : 'Greenora Grower',
      bio: (json['bio'] as String?) ?? 'Growing a calmer, greener home.',
      location: (json['location'] as String?) ?? 'Portland, OR',
      gardenStyle:
          (json['gardenStyle'] as String?) ?? 'Terracotta & Organic Herbs',
      avatarBytes: decodedBytes,
    );
  }
}
