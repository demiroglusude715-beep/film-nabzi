// WordPiece tokenizer: notebook'taki sade_wordpiece fonksiyonunun satır satır karşılığı.
// Her kelime için sözlükteki en uzun eşleşen parça soldan sağa alınıyor; kelimenin
// ilk parçasından sonraki parçalar "##" önekiyle aranıyor. Hiç eşleşme bulunamazsa
// kelimenin tamamı tek bir [UNK] oluyor.

import 'app_config.dart';

class WordPiece {
  WordPiece._(this.config, this.vocab, this.idToToken);

  final AppConfig config;
  final Map<String, int> vocab;
  final List<String> idToToken;

  /// vocab.txt: satır numarası = token id
  factory WordPiece.fromVocabText(String text, AppConfig config) {
    final lines = text.split('\n');
    final tokens = <String>[];
    for (final line in lines) {
      tokens.add(line.endsWith('\r') ? line.substring(0, line.length - 1) : line);
    }
    while (tokens.isNotEmpty && tokens.last.isEmpty) {
      tokens.removeLast();
    }
    final vocab = <String, int>{};
    for (var i = 0; i < tokens.length; i++) {
      vocab[tokens[i]] = i;
    }
    return WordPiece._(config, vocab, tokens);
  }

  int get size => idToToken.length;

  List<int> encode(String modelText) {
    final ids = <int>[];
    for (final m in config.pieceRegex.allMatches(modelText)) {
      final word = m[0]!;
      if (word.length > config.maxCharsPerWord) {
        ids.add(config.unkId);
        continue;
      }
      final pieces = <int>[];
      var start = 0;
      var bad = false;
      while (start < word.length) {
        var end = word.length;
        int? found;
        while (start < end) {
          var sub = word.substring(start, end);
          if (start > 0) sub = '${config.piecePrefix}$sub';
          final id = vocab[sub];
          if (id != null) {
            found = id;
            break;
          }
          end--;
        }
        if (found == null) {
          bad = true;
          break;
        }
        pieces.add(found);
        start = end;
      }
      if (bad) {
        ids.add(config.unkId);
      } else {
        ids.addAll(pieces);
      }
    }
    return ids;
  }

  /// Python: pad_sequences(padding="pre", truncating="pre")
  /// Uzunsa SON maxlen id alınır, kısaysa başa 0 eklenir.
  List<int> toModelInput(List<int> ids) {
    final n = config.maxlen;
    final kept = ids.length > n ? ids.sublist(ids.length - n) : ids;
    return <int>[...List<int>.filled(n - kept.length, config.padId), ...kept];
  }

  List<String> tokensOf(List<int> ids) =>
      [for (final i in ids) (i >= 0 && i < idToToken.length) ? idToToken[i] : '[UNK]'];
}
