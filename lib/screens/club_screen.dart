import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club.dart';
import '../providers/auth_provider.dart';
import '../providers/clubs_provider.dart';
import '../theme/app_theme.dart';
import '../utils/club_actions.dart';
import '../utils/genre_icons.dart';
import '../utils/snackbars.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/post_card.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/tag_chip.dart';

class ClubScreen extends StatefulWidget {
  const ClubScreen({super.key, required this.club});

  final Club club;

  @override
  State<ClubScreen> createState() => _ClubScreenState();
}

class _ClubScreenState extends State<ClubScreen> {
  final _controller = TextEditingController();

  Club get club => widget.club;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      showAppSnackBar(context, 'Write something first');
      return;
    }

    if (!await ensureCanParticipate(context, club.id)) return;
    if (!mounted) return;

    final author = context.read<AuthProvider>().displayName;
    context.read<ClubsProvider>().addPost(club.id, author, text);

    _controller.clear();
    FocusScope.of(context).unfocus();
    showAppSnackBar(context, 'Post published');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    final clubs = context.watch<ClubsProvider>();
    final joined = clubs.isJoined(club.id);
    final posts = clubs.postsFor(club.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(club.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: const [ProfileAvatar()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: c.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 2,
            shadowColor: c.shadow,
            shape: AppTheme.cardShape,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: c.chip,
                        child: Icon(
                          genreIcon(club.genre),
                          size: 28,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(club.name, style: text.titleLarge),
                            const SizedBox(height: 4),
                            TagChip(club.genre),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(club.description, style: text.bodyMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${clubs.membersOf(club)} members · '
                        '${posts.length} posts',
                        style: text.bodySmall,
                      ),
                      joined
                          ? OutlinedButton(
                              onPressed: () => toggleJoinClub(context, club),
                              child: const Text('Joined'),
                            )
                          : ElevatedButton(
                              onPressed: () => toggleJoinClub(context, club),
                              child: const Text('Join club'),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text('Start a discussion', style: text.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            minLines: 2,
            maxLines: 5,
            style: text.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Share a thought, a question or a recommendation...',
              hintStyle: TextStyle(color: c.muted, fontSize: 14),
              filled: true,
              fillColor: c.chip,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _publish,
              icon: const Icon(Icons.send_rounded, size: 16),
              label: const Text('Post'),
            ),
          ),
          const SizedBox(height: 16),

          Text('Discussions', style: text.titleMedium),
          const SizedBox(height: 8),
          if (posts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No posts yet. Be the first to start a discussion!',
                style: text.bodySmall,
              ),
            )
          else
            for (final post in posts)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PostCard(key: ValueKey(post.id), post: post),
              ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}