import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/seed_clubs.dart';
import '../models/club.dart';
import '../providers/clubs_provider.dart';
import '../widgets/club_card.dart';
import '../widgets/profile_avatar.dart';
import 'club_screen.dart';

enum ClubSort { popular, alphabetical, active }

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  ClubSort _sort = ClubSort.popular;
  String _genre = 'All';

  static final _genres = ['All', ...{for (final club in allClubs) club.genre}];

  String _sortLabel(ClubSort sort) => switch (sort) {
        ClubSort.popular => 'Most members',
        ClubSort.alphabetical => 'A to Z',
        ClubSort.active => 'Most active',
      };

  List<Club> _visibleClubs(ClubsProvider provider) {
    final list = allClubs
        .where((club) => _genre == 'All' || club.genre == _genre)
        .toList();

    switch (_sort) {
      case ClubSort.popular:
        list.sort(
          (a, b) => provider.membersOf(b).compareTo(provider.membersOf(a)),
        );
      case ClubSort.alphabetical:
        list.sort((a, b) => a.name.compareTo(b.name));
      case ClubSort.active:
        list.sort(
          (a, b) =>
              provider.postCount(b.id).compareTo(provider.postCount(a.id)),
        );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final provider = context.watch<ClubsProvider>();
    final clubs = _visibleClubs(provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clubs'),
        actions: const [ProfileAvatar()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              scrollDirection: Axis.horizontal,
              itemCount: _genres.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final genre = _genres[index];
                final selected = genre == _genre;

                return ChoiceChip(
                  label: Text(genre),
                  selected: selected,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  labelStyle: TextStyle(fontSize: 13),
                  onSelected: (_) => setState(() => _genre = genre),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${clubs.length} club${clubs.length == 1 ? '' : 's'}',
                    style: text.bodySmall,
                  ),
                ),
                Text('Sort: ', style: text.bodySmall),
                DropdownButton<ClubSort>(
                  value: _sort,
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  style: text.bodyMedium,
                  items: [
                    for (final sort in ClubSort.values)
                      DropdownMenuItem(
                        value: sort,
                        child: Text(_sortLabel(sort)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _sort = value);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: clubs.isEmpty
                ? Center(
                    child: Text('No clubs in this genre', style: text.bodySmall),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: clubs.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final club = clubs[index];
                      return ClubCard(
                        club: club,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ClubScreen(club: club),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}