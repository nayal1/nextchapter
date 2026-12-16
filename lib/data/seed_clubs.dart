import '../models/club.dart';
import '../models/club_post.dart';

const allClubs = <Club>[
  Club(
    id: 'noir',
    name: 'Midnight Detectives',
    genre: 'Mystery',
    description: 'Cold cases, plot twists and theories about who did it.',
    baseMembers: 128,
  ),
  Club(
    id: 'cozy',
    name: 'Cozy Mystery Corner',
    genre: 'Mystery',
    description: 'Tea, small villages and gentle puzzles.',
    baseMembers: 64,
  ),
  Club(
    id: 'fantasy',
    name: 'Realm Walkers',
    genre: 'Fantasy',
    description: 'Dragons, maps and magic systems we love to argue about.',
    baseMembers: 214,
  ),
  Club(
    id: 'scifi',
    name: 'Orbit Readers',
    genre: 'Sci-Fi',
    description: 'Space travel, big ideas and the future of everything.',
    baseMembers: 176,
  ),
  Club(
    id: 'romance',
    name: 'Slow Burn Society',
    genre: 'Romance',
    description: 'Love stories worth waiting for, one chapter at a time.',
    baseMembers: 143,
  ),
  Club(
    id: 'fiction',
    name: 'Evening Chapters',
    genre: 'Fiction',
    description: 'A relaxed circle for novels that stay with you.',
    baseMembers: 98,
  ),
  Club(
    id: 'selfhelp',
    name: 'Small Steps Club',
    genre: 'Self-Help',
    description: 'Books and habits that make ordinary days better.',
    baseMembers: 87,
  ),
  Club(
    id: 'business',
    name: 'Founders Shelf',
    genre: 'Business',
    description: 'Startups, strategy and lessons from people who built things.',
    baseMembers: 112,
  ),
  Club(
    id: 'history',
    name: 'Time Travellers',
    genre: 'History',
    description: 'Stories from the past, from ancient cities to modern eras.',
    baseMembers: 76,
  ),
];

List<ClubPost> buildSeedPosts() {
  final now = DateTime.now();

  ClubComment comment(String author, String text, Duration ago) =>
      ClubComment(author: author, text: text, createdAt: now.subtract(ago));

  ClubPost post(
    String id,
    String clubId,
    String author,
    String text,
    Duration ago,
    int likes, [
    List<ClubComment> comments = const [],
  ]) =>
      ClubPost(
        id: id,
        clubId: clubId,
        author: author,
        text: text,
        createdAt: now.subtract(ago),
        likes: likes,
        comments: List.of(comments),
      );

  return [
    post(
      'seed1',
      'noir',
      'Aigerim',
      'Just finished a mystery where the narrator lies from the first page. '
          'Did anyone else suspect the gardener too?',
      const Duration(hours: 3),
      12,
      [
        comment('Daniyar', 'The gardener was my first guess as well!',
            const Duration(hours: 2)),
        comment('Sofia', 'No spoilers please, I am on chapter 9.',
            const Duration(minutes: 50)),
      ],
    ),
    post(
      'seed2',
      'noir',
      'Marco',
      'Question for the club: do you read the last page first, or never?',
      const Duration(days: 1, hours: 4),
      7,
    ),
    post(
      'seed3',
      'fantasy',
      'Lena',
      'Which fictional map would you most like to walk through? '
          'I am voting for anything with mountains and a tiny village.',
      const Duration(hours: 8),
      19,
      [
        comment('Aigerim', 'A floating island, no doubt.',
            const Duration(hours: 6)),
      ],
    ),
    post(
      'seed4',
      'scifi',
      'Daniyar',
      'Looking for a space story that focuses on people, not battles. '
          'Recommendations welcome!',
      const Duration(days: 2),
      9,
      [
        comment('Lena', 'Try something quiet about a long voyage.',
            const Duration(days: 1, hours: 20)),
      ],
    ),
    post(
      'seed5',
      'romance',
      'Sofia',
      'Slow burn or instant spark? Tell me what works better for you.',
      const Duration(hours: 12),
      15,
    ),
    post(
      'seed6',
      'fiction',
      'Marco',
      'A book that made you stop and stare at the wall for five minutes. '
          'Mine is on my nightstand right now.',
      const Duration(days: 3),
      11,
    ),
    post(
      'seed7',
      'selfhelp',
      'Aigerim',
      'Week two of reading twenty pages every morning. '
          'Small, but it actually sticks.',
      const Duration(hours: 20),
      14,
      [
        comment('Sofia', 'Same here! The morning slot is the key.',
            const Duration(hours: 18)),
      ],
    ),
    post(
      'seed8',
      'business',
      'Lena',
      'What is one business book you would hand to every first-time founder?',
      const Duration(days: 1),
      8,
    ),
    post(
      'seed9',
      'history',
      'Daniyar',
      'Reading about old trade routes and amazed how connected the world '
          'already was centuries ago.',
      const Duration(days: 4),
      6,
    ),
    post(
      'seed10',
      'cozy',
      'Sofia',
      'A rainy day, a blanket and a village mystery. Perfect combination.',
      const Duration(hours: 30),
      10,
    ),
  ];
}