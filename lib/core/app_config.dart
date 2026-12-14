// config.json dosyasını okuyan sınıf.
// Notebook'taki Bölüm 11.2'de yazılan config.json'daki bütün sabitler buradan okunuyor,
// böylece Python tarafında bir şey değişirse uygulama kodunu değiştirmek gerekmiyor.

class AppConfig {
  AppConfig._({
    required this.maxlen,
    required this.padId,
    required this.unkId,
    required this.threshold,
    required this.piecePrefix,
    required this.maxCharsPerWord,
    required this.pieceRegex,
    required this.htmlRegex,
    required this.urlRegex,
    required this.parenRegex,
    required this.elongationRegex,
    required this.disallowedRegex,
    required this.spacesRegex,
    required this.asciiMap,
    required this.trHints,
    required this.enHints,
    required this.trLetters,
    required this.modelName,
    required this.modelType,
    required this.metrics,
  });

  final int maxlen;
  final int padId;
  final int unkId;
  final double threshold;

  final String piecePrefix;
  final int maxCharsPerWord;
  final RegExp pieceRegex;

  final RegExp htmlRegex;
  final RegExp urlRegex;
  final RegExp parenRegex;
  final RegExp elongationRegex;
  final RegExp disallowedRegex;
  final RegExp spacesRegex;

  final Map<String, String> asciiMap;

  final Set<String> trHints;
  final Set<String> enHints;
  final String trLetters;

  final String modelName;
  final String modelType;
  final Map<String, dynamic> metrics;

  factory AppConfig.fromJson(Map<String, dynamic> j) {
    final wp = j['wordpiece'] as Map<String, dynamic>;
    final rx = j['regexler'] as Map<String, dynamic>;
    final ascii = j['ascii_tablo'] as Map<String, dynamic>;
    final lang = j['dil_tespiti'] as Map<String, dynamic>;

    // ASCII tablosu: kaynak[i] -> hedef[i]
    final from = (ascii['kaynak'] as String).split('');
    final to = (ascii['hedef'] as String).split('');
    final map = <String, String>{};
    for (var i = 0; i < from.length && i < to.length; i++) {
      map[from[i]] = to[i];
    }

    return AppConfig._(
      maxlen: (j['maxlen'] as num).toInt(),
      padId: (j['pad_id'] as num).toInt(),
      unkId: (j['unk_id'] as num).toInt(),
      threshold: (j['esik'] as num).toDouble(),
      piecePrefix: wp['devam_oneki'] as String,
      maxCharsPerWord: (wp['max_karakter'] as num).toInt(),
      pieceRegex: RegExp(wp['parcalama_regex'] as String),
      htmlRegex: RegExp(rx['html'] as String),
      urlRegex: RegExp(rx['url'] as String),
      parenRegex: RegExp(rx['parantez'] as String),
      elongationRegex: RegExp(rx['uzatma'] as String),
      disallowedRegex: RegExp(rx['izinsiz'] as String),
      spacesRegex: RegExp(rx['bosluk'] as String),
      asciiMap: map,
      trHints: Set<String>.from(lang['tr_ipucu'] as List),
      enHints: Set<String>.from(lang['en_ipucu'] as List),
      trLetters: lang['tr_harfler'] as String,
      modelName: (j['model_adi'] ?? '') as String,
      modelType: (j['model_tipi'] ?? '') as String,
      metrics: Map<String, dynamic>.from((j['basari'] ?? <String, dynamic>{}) as Map),
    );
  }

  double metric(String key) => ((metrics[key] ?? 0) as num).toDouble();
}
