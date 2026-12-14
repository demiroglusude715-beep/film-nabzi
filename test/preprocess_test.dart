// Ön işleme + WordPiece'in Python'la birebir aynı çalıştığını doğrulayan testler.
// esleme_testleri.json, notebook'un Bölüm 11.2'sinde üretildi.
// Çalıştırmak için: flutter test

import 'dart:convert';
import 'dart:io';

import 'package:film_nabzi/core/app_config.dart';
import 'package:film_nabzi/core/preprocess.dart';
import 'package:film_nabzi/core/wordpiece.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final config = AppConfig.fromJson(
      jsonDecode(File('assets/config.json').readAsStringSync()) as Map<String, dynamic>);
  final wp = WordPiece.fromVocabText(File('assets/vocab.txt').readAsStringSync(), config);
  final pre = Preprocessor(config);
  final testler = jsonDecode(File('assets/esleme_testleri.json').readAsStringSync()) as List;

  test('sözlük boyutu', () {
    expect(wp.size, greaterThan(1000));
    expect(wp.vocab['[PAD]'], config.padId);
    expect(wp.vocab['[UNK]'], config.unkId);
  });

  for (var i = 0; i < testler.length; i++) {
    final t = testler[i] as Map<String, dynamic>;
    final girdi = t['girdi'] as String;
    final kisa = girdi.length > 40 ? '${girdi.substring(0, 40)}…' : girdi;
    test('örnek $i: $kisa', () {
      expect(pre.detectLanguage(girdi), t['dil'], reason: 'dil tespiti');
      final norm = pre.normalize(girdi, t['dil'] as String);
      expect(norm, t['normalize'], reason: 'normalizasyon');
      final mt = pre.asciiFold(norm);
      expect(mt, t['model_metni'], reason: 'ASCII sadeleştirme');
      final ids = wp.encode(mt);
      expect(ids, List<int>.from(t['idler'] as List), reason: 'WordPiece');
      expect(wp.toModelInput(ids), List<int>.from(t['giris_dizisi'] as List), reason: 'doldurma');
    });
  }
}
