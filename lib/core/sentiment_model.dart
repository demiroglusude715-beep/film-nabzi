// TFLite modelini yükleyip çalıştıran sınıf.
// Giriş: int32[1, 256] token id dizisi, çıkış: float32[1, 1] = olumlu olma olasılığı.

import 'package:tflite_flutter/tflite_flutter.dart';

class SentimentModel {
  SentimentModel._(this._interpreter);

  final Interpreter _interpreter;

  static Future<SentimentModel> load() async {
    final interpreter = await Interpreter.fromAsset('assets/model.tflite');
    return SentimentModel._(interpreter);
  }

  double predict(List<int> input) {
    final output = [List<double>.filled(1, 0.0)];
    _interpreter.run([input], output);
    return output[0][0];
  }

  void close() => _interpreter.close();
}
