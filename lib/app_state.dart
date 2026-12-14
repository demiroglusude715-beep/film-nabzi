// Uygulamanın ortak durumu: model, tokenizer, geçmiş, tema ve son analiz.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/analyzer.dart';
import 'core/app_config.dart';
import 'core/history_store.dart';
import 'core/preprocess.dart';
import 'core/sentiment_model.dart';
import 'core/wordpiece.dart';

class AppState extends ChangeNotifier {
  AppConfig? config;
  WordPiece? wordPiece;
  Analyzer? analyzer;

  bool ready = false;
  int modelBytes = 0;
  String? loadError;

  ThemeMode themeMode = ThemeMode.dark;
  final HistoryStore history = HistoryStore();

  AnalysisResult? last;
  bool importanceRunning = false;

  static const _themeKey = 'tema_v1';

  Future<void> init() async {
    final started = DateTime.now();
    try {
      final prefs = await SharedPreferences.getInstance();
      themeMode = ThemeMode.values[prefs.getInt(_themeKey) ?? ThemeMode.dark.index];

      final cfg = AppConfig.fromJson(
          jsonDecode(await rootBundle.loadString('assets/config.json')) as Map<String, dynamic>);
      final wp = WordPiece.fromVocabText(await rootBundle.loadString('assets/vocab.txt'), cfg);
      final model = await SentimentModel.load();
      modelBytes = (await rootBundle.load('assets/model.tflite')).lengthInBytes;
      await history.load();

      config = cfg;
      wordPiece = wp;
      analyzer = Analyzer(config: cfg, pre: Preprocessor(cfg), wordPiece: wp, model: model);

      // açılış ekranı bir anda kaybolmasın
      final gecen = DateTime.now().difference(started);
      const enAz = Duration(milliseconds: 1400);
      if (gecen < enAz) await Future<void>.delayed(enAz - gecen);
      ready = true;
    } catch (e) {
      loadError = e.toString();
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    themeMode = m;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, m.index);
  }

  Future<AnalysisResult> analyze(String text) async {
    final a = analyzer!;
    final r = a.analyze(text);
    last = r;
    importanceRunning = true;
    notifyListeners();
    await history.add(HistoryEntry(text: text, lang: r.lang, probability: r.probability, time: DateTime.now()));
    notifyListeners();

    final imp = await a.wordImportances(r);
    if (identical(last, r)) {
      r.importances = imp;
      importanceRunning = false;
      notifyListeners();
    }
    return r;
  }

  /// Geçmişteki bir yorumu geçmişe tekrar eklemeden yeniden açar.
  Future<void> reopen(String text) async {
    final a = analyzer!;
    final r = a.analyze(text);
    last = r;
    importanceRunning = true;
    notifyListeners();
    final imp = await a.wordImportances(r);
    if (identical(last, r)) {
      r.importances = imp;
      importanceRunning = false;
      notifyListeners();
    }
  }

  Future<void> removeHistory(int i) async {
    await history.removeAt(i);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await history.clear();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
