// Yapılan analizleri telefonda yerel olarak saklar (internet yok, sunucu yok).

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  HistoryEntry({required this.text, required this.lang, required this.probability, required this.time});

  final String text;
  final String lang;
  final double probability;
  final DateTime time;

  Map<String, dynamic> toJson() =>
      {'t': text, 'l': lang, 'p': probability, 'z': time.millisecondsSinceEpoch};

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        text: j['t'] as String,
        lang: j['l'] as String,
        probability: (j['p'] as num).toDouble(),
        time: DateTime.fromMillisecondsSinceEpoch((j['z'] as num).toInt()),
      );
}

class HistoryStore {
  static const _key = 'gecmis_v1';
  static const _limit = 100;

  final List<HistoryEntry> items = [];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const <String>[];
    items
      ..clear()
      ..addAll(raw.map((s) => HistoryEntry.fromJson(jsonDecode(s) as Map<String, dynamic>)));
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, items.map((e) => jsonEncode(e.toJson())).toList());
  }

  Future<void> add(HistoryEntry e) async {
    items.insert(0, e);
    if (items.length > _limit) items.removeRange(_limit, items.length);
    await _save();
  }

  Future<void> removeAt(int i) async {
    items.removeAt(i);
    await _save();
  }

  Future<void> clear() async {
    items.clear();
    await _save();
  }
}
