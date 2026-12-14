// Ön işleme: notebook'taki dil_tespit, normalize_et ve ascii_katla fonksiyonlarının
// birebir Dart karşılığı. Model eğitimde gördüğü metnin aynısını görmezse sessizce
// yanlış sonuç verir; bu yüzden adımların sırası ve kuralları Python'la aynı tutuldu.
// Doğruluğu test/preprocess_test.dart ile esleme_testleri.json üzerinden kontrol ediliyor.

import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'app_config.dart';

class Preprocessor {
  Preprocessor(this.config);

  final AppConfig config;

  static final RegExp _trWords = RegExp(r"[a-zçğıöşü']+");
  static final RegExp _enWords = RegExp(r"[a-z']+");

  /// Python: turkce_kucult -> önce I→ı, İ→i, sonra lower()
  static String turkishLower(String s) =>
      s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

  /// Python: dil_tespit (ham metin üzerinde çalışır)
  String detectLanguage(String raw) {
    final sTr = turkishLower(raw);
    final sEn = raw.toLowerCase();

    var tr = 0;
    for (final m in _trWords.allMatches(sTr)) {
      if (config.trHints.contains(m[0])) tr++;
    }
    for (final ch in config.trLetters.split('')) {
      if (sEn.contains(ch)) {
        tr += 3;
        break;
      }
    }

    var en = 0;
    for (final m in _enWords.allMatches(sEn)) {
      if (config.enHints.contains(m[0])) en++;
    }
    return tr > en ? 'tr' : 'en';
  }

  /// Python: normalize_et
  String normalize(String raw, String lang) {
    var s = unorm.nfc(raw); //                                1) NFC
    s = s.replaceAll(config.htmlRegex, ' '); //               2) HTML etiketleri
    s = s.replaceAll(config.urlRegex, ' '); //                3) linkler
    s = lang == 'tr' ? turkishLower(s) : s.toLowerCase(); //  4) dile göre küçültme
    s = s.replaceAll(config.parenRegex, ' '); //              5) -lrb- / -rrb-
    s = s.replaceAllMapped(
        config.elongationRegex, (m) => '${m[1]}${m[1]}'); //   6) "çooook" -> "çook"
    s = s.replaceAll(config.disallowedRegex, ' '); //         7) izin verilmeyen karakterler
    s = s.replaceAll(config.spacesRegex, ' ').trim(); //      8) boşluklar
    return s;
  }

  /// Python: ascii_katla (ç→c, ğ→g, ı→i, ö→o, ş→s, ü→u …)
  String asciiFold(String s) {
    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(config.asciiMap[ch] ?? ch);
    }
    return b.toString();
  }
}
