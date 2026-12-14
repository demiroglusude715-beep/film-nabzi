// Uygulamanın bütün hattı: dil tespiti → normalizasyon → ASCII → WordPiece → doldurma → model.
// Notebook'taki tahmin_et ve kelime_onemleri fonksiyonlarının karşılığı.

import 'dart:math' as math;

import 'app_config.dart';
import 'preprocess.dart';
import 'sentiment_model.dart';
import 'wordpiece.dart';

class AnalysisResult {
  AnalysisResult({
    required this.raw,
    required this.lang,
    required this.normalized,
    required this.modelText,
    required this.ids,
    required this.input,
    required this.probability,
    required this.elapsedMs,
    required this.threshold,
    required this.maxlen,
  });

  final String raw;
  final String lang;
  final String normalized;
  final String modelText;
  final List<int> ids;
  final List<int> input;
  final double probability; // olumlu olasılığı
  final double elapsedMs;
  final double threshold;
  final int maxlen;

  /// Kelime önemleri (occlusion). Arka planda hesaplanınca doluyor.
  List<double>? importances;

  bool get isPositive => probability >= threshold;
  double get confidence => isPositive ? probability : 1 - probability;
  bool get truncated => ids.length > maxlen;
  List<String> get words =>
      modelText.isEmpty ? const <String>[] : modelText.split(' ');
}

class Analyzer {
  Analyzer({required this.config, required this.pre, required this.wordPiece, required this.model});

  final AppConfig config;
  final Preprocessor pre;
  final WordPiece wordPiece;
  final SentimentModel model;

  static const int maxImportanceWords = 60;

  AnalysisResult analyze(String raw) {
    final sw = Stopwatch()..start();
    final lang = pre.detectLanguage(raw);
    final normalized = pre.normalize(raw, lang);
    final modelText = pre.asciiFold(normalized);
    final ids = wordPiece.encode(modelText);
    final input = wordPiece.toModelInput(ids);
    final p = model.predict(input);
    sw.stop();
    return AnalysisResult(
      raw: raw,
      lang: lang,
      normalized: normalized,
      modelText: modelText,
      ids: ids,
      input: input,
      probability: p,
      elapsedMs: sw.elapsedMicroseconds / 1000.0,
      threshold: config.threshold,
      maxlen: config.maxlen,
    );
  }

  double predictModelText(String modelText) =>
      model.predict(wordPiece.toModelInput(wordPiece.encode(modelText)));

  /// Her kelimeyi tek tek çıkarıp olasılığın ne kadar değiştiğine bakar.
  /// önem = p(tam) - p(kelimesiz) → pozitifse kelime olumluya itiyor.
  Future<List<double>> wordImportances(AnalysisResult r) async {
    final words = r.words;
    final n = math.min(words.length, maxImportanceWords);
    final out = List<double>.filled(words.length, 0.0);
    for (var i = 0; i < n; i++) {
      final reduced = [...words.sublist(0, i), ...words.sublist(i + 1)].join(' ');
      out[i] = r.probability - predictModelText(reduced);
      // arayüz donmasın diye her tahminden sonra kontrolü geri ver
      await Future<void>.delayed(Duration.zero);
    }
    return out;
  }
}
