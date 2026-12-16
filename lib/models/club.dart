class Club {
  const Club({
    required this.id,
    required this.name,
    required this.genre,
    required this.description,
    required this.baseMembers,
  });

  final String id;
  final String name;
  final String genre;
  final String description;
  final int baseMembers; // участники до вас
}