import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club_post.dart';
import '../providers/auth_provider.dart';
import '../providers/clubs_provider.dart';
import '../theme/app_theme.dart';
import '../utils/club_actions.dart';
import '../utils/time_ago.dart';

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post});

  final ClubPost post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final _controller = TextEditingController();
  bool _expanded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (!await ensureCanParticipate(context, widget.post.clubId)) return;
    if (!mounted) return;

    final author = context.read<AuthProvider>().displayName;
    context.read<ClubsProvider>().addComment(widget.post.id, author, text);

    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final post = widget.post;

    return Card(
      margin: EdgeInsets.zero,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: c.shadow,
      shape: AppTheme.cardShape,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: c.chip,
                  child: Text(
                    post.author.isEmpty ? '?' : post.author[0].toUpperCase(),
                    style: TextStyle(color: c.primary),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      Text(timeAgo(post.createdAt), style: text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.text, style: text.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => toggleLikePost(context, post),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          post.likedByMe
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 20,
                          color: post.likedByMe ? c.heart : c.muted,
                        ),
                        const SizedBox(width: 4),
                        Text('${post.likes}', style: text.bodySmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 20,
                          color: _expanded ? c.primary : c.muted,
                        ),
                        const SizedBox(width: 4),
                        Text('${post.comments.length}', style: text.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_expanded) ...[
              Divider(color: c.border),
              if (post.comments.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('No comments yet.', style: text.bodySmall),
                )
              else
                for (final comment in post.comments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                comment.author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: c.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              timeAgo(comment.createdAt),
                              style: text.bodySmall?.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(comment.text, style: text.bodyMedium),
                      ],
                    ),
                  ),
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendComment(),
                style: text.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Write a comment...',
                  hintStyle: TextStyle(color: c.muted, fontSize: 14),
                  filled: true,
                  fillColor: c.chip,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  suffixIcon: IconButton(
                    onPressed: _sendComment,
                    icon: Icon(Icons.send_rounded, size: 20, color: c.primary),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}