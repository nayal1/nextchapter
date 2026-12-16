class ClubComment {
  const ClubComment({
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String author;
  final String text;
  final DateTime createdAt;

  factory ClubComment.fromJson(Map<String, dynamic> json) {
    return ClubComment(
      author: json['author'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'author': author,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };
}

class ClubPost {
  ClubPost({
    required this.id,
    required this.clubId,
    required this.author,
    required this.text,
    required this.createdAt,
    this.likes = 0,
    this.likedByMe = false,
    List<ClubComment>? comments,
  }) : comments = comments ?? [];

  final String id;
  final String clubId;
  final String author;
  final String text;
  final DateTime createdAt;
  int likes;
  bool likedByMe;
  final List<ClubComment> comments;

  factory ClubPost.fromJson(Map<String, dynamic> json) {
    final rawComments = json['comments'] as List? ?? const [];
    return ClubPost(
      id: json['id'] as String,
      clubId: json['clubId'] as String,
      author: json['author'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      likedByMe: json['likedByMe'] as bool? ?? false,
      comments: [
        for (final item in rawComments)
          ClubComment.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'clubId': clubId,
        'author': author,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'likes': likes,
        'likedByMe': likedByMe,
        'comments': comments.map((c) => c.toJson()).toList(),
      };
}