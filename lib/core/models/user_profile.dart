/// Lightweight signed-in user model matching `users/{uid}` (no mastery yet).
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.scanCount = 0,
  });

  final String uid;
  final String name;
  final String email;
  final String? avatarUrl;
  final int scanCount;

  Map<String, Object?> toCreateMap({required Object serverTimestamp}) {
    return {
      'name': _clamp(name.trim().isEmpty ? 'Student' : name.trim(), 100),
      'email': email.trim(),
      if (avatarUrl != null && _isHttpUrl(avatarUrl!))
        'avatarUrl': _clamp(avatarUrl!.trim(), 1000),
      'scanCount': scanCount < 0 ? 0 : scanCount,
      'createdAt': serverTimestamp,
      'updatedAt': serverTimestamp,
    };
  }

  static bool _isHttpUrl(String value) =>
      value.startsWith('https://') || value.startsWith('http://');

  static String _clamp(String value, int maxLen) =>
      value.length <= maxLen ? value : value.substring(0, maxLen);
}
