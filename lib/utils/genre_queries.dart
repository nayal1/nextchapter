const _eng = ' AND language:eng';

const _known = <String, String>{
  'Fiction': 'subject:fiction$_eng',
  'Fantasy': 'subject:fantasy$_eng',
  'Sci-Fi': 'subject:"science fiction"$_eng',
  'Mystery': 'subject:mystery$_eng',
  'Romance': 'subject:romance$_eng',
  'Self-Help': 'subject:"self-help"$_eng',
  'Business': 'subject:business$_eng',
  'History': 'subject:history$_eng',
};

String genreQuery(String genre) =>
    _known[genre] ?? 'subject:"${genre.toLowerCase()}"$_eng';