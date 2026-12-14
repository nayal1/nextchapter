class WorkDetails {
  const WorkDetails({this.description = '', this.coverIds = const []});

  final String description;
  final List<int> coverIds;

  factory WorkDetails.fromJson(Map<String, dynamic> json) {
    final rawDescription = json['description'];
    var description = '';
    if (rawDescription is String) {
      description = rawDescription;
    } else if (rawDescription is Map && rawDescription['value'] is String) {
      description = rawDescription['value'] as String;
    }

    final rawCovers = json['covers'];
    final covers = <int>[];
    if (rawCovers is List) {
      for (final cover in rawCovers) {
        if (cover is num && cover > 0 && !covers.contains(cover.toInt())) {
          covers.add(cover.toInt());
        }
      }
    }

    return WorkDetails(
      description: _cleanDescription(description),
      coverIds: covers.take(6).toList(),
    );
  }
}

String _cleanDescription(String text) {
  var result = text.split(RegExp(r'\r?\n\s*-{3,}')).first;
  result = result.replaceAllMapped(
    RegExp(r'\[([^\]]+)\]\([^)]*\)'),
    (match) => match.group(1) ?? '',
  );
  result = result
      .replaceAll('**', '')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return result.trim();
}