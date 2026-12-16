import 'package:flutter/foundation.dart';

import '../data/seed_clubs.dart';
import '../models/club.dart';
import '../models/club_post.dart';
import '../services/storage_service.dart';

class ClubsProvider extends ChangeNotifier {
  ClubsProvider(this._storage) {
    _load();
  }

  static const _postsKey = 'club_posts';
  static const _joinedKey = 'club_joined';

  final StorageService _storage;
  List<ClubPost> _posts = [];
  Set<String> _joined = {};

  bool isJoined(String clubId) => _joined.contains(clubId);

  int membersOf(Club club) =>
      club.baseMembers + (_joined.contains(club.id) ? 1 : 0);

  int postCount(String clubId) =>
      _posts.where((post) => post.clubId == clubId).length;

  List<ClubPost> postsFor(String clubId) {
    final list = _posts.where((post) => post.clubId == clubId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void toggleJoin(String clubId) {
    if (_joined.contains(clubId)) {
      _joined.remove(clubId);
    } else {
      _joined.add(clubId);
    }
    notifyListeners();
    _storage.writeJson(_joinedKey, _joined.toList());
  }

  void addPost(String clubId, String author, String text) {
    _posts.add(
      ClubPost(
        id: 'p${DateTime.now().microsecondsSinceEpoch}',
        clubId: clubId,
        author: author,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    _savePosts();
  }

  void toggleLike(String postId) {
    final post = _find(postId);
    if (post == null) return;

    if (post.likedByMe) {
      post.likedByMe = false;
      post.likes -= 1;
    } else {
      post.likedByMe = true;
      post.likes += 1;
    }
    _savePosts();
  }

  void addComment(String postId, String author, String text) {
    final post = _find(postId);
    if (post == null) return;

    post.comments.add(
      ClubComment(author: author, text: text, createdAt: DateTime.now()),
    );
    _savePosts();
  }

  ClubPost? _find(String postId) {
    final index = _posts.indexWhere((post) => post.id == postId);
    return index == -1 ? null : _posts[index];
  }

  void _savePosts() {
    notifyListeners();
    _storage.writeJson(_postsKey, _posts.map((p) => p.toJson()).toList());
  }

  void _load() {
    try {
      final rawPosts = _storage.readJson(_postsKey);
      if (rawPosts is List) {
        _posts = [
          for (final item in rawPosts)
            if (item is Map<String, dynamic>) ClubPost.fromJson(item),
        ];
      } else {
        _posts = buildSeedPosts();
        _storage.writeJson(_postsKey, _posts.map((p) => p.toJson()).toList());
      }

      final rawJoined = _storage.readJson(_joinedKey);
      if (rawJoined is List) {
        _joined = rawJoined.whereType<String>().toSet();
      }
    } catch (_) {
      _posts = buildSeedPosts();
      _joined = {};
    }
  }
}