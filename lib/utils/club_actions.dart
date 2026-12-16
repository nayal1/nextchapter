import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/club.dart';
import '../models/club_post.dart';
import '../providers/clubs_provider.dart';
import 'auth_guard.dart';
import 'snackbars.dart';

Future<void> toggleJoinClub(BuildContext context, Club club) async {
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  final clubs = context.read<ClubsProvider>();
  final wasJoined = clubs.isJoined(club.id);
  clubs.toggleJoin(club.id);

  showAppSnackBar(
    context,
    wasJoined ? 'You left ${club.name}' : 'Welcome to ${club.name}!',
  );
}

Future<bool> ensureCanParticipate(BuildContext context, String clubId) async {
  if (!await requireLogin(context)) return false;
  if (!context.mounted) return false;

  if (!context.read<ClubsProvider>().isJoined(clubId)) {
    showAppSnackBar(context, 'Join the club to take part in discussions');
    return false;
  }
  return true;
}

Future<void> toggleLikePost(BuildContext context, ClubPost post) async {
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  context.read<ClubsProvider>().toggleLike(post.id);
}