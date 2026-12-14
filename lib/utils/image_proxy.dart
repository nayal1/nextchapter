/// Обложки Open Library лежат на archive.org, а он у нас часто не отвечает.
/// Поэтому качаем их через бесплатный кэширующий прокси wsrv.nl.
String proxiedImageUrl(String url) =>
    Uri.https('wsrv.nl', '/', {'url': url}).toString();