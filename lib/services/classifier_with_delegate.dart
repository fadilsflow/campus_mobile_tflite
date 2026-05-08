import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

enum DelegateType { cpu, gpu, nnapi }

class ClassifierWithDelegate {
  Interpreter? _interpreter;
  List<String>? _labels;
  static const int inputSize = 224;
  bool _isReady = false;
  DelegateType _currentDelegate = DelegateType.cpu;

  bool get isReady => _isReady;
  DelegateType get currentDelegate => _currentDelegate;

  Future<void> loadModel({DelegateType delegate = DelegateType.cpu}) async {
    try {
      _currentDelegate = delegate;
      final options = InterpreterOptions();

      switch (delegate) {
        case DelegateType.gpu:
          options.addDelegate(GpuDelegateV2());
          print('Using GPU delegate');
          break;
        case DelegateType.nnapi:
          options.useNnApiForAndroid = true;
          print('Using NNAPI delegate');
          break;
        case DelegateType.cpu:
          options.threads = 4;
          print('Using CPU delegate with 4 threads');
          break;
      }

      _interpreter = await Interpreter.fromAsset(
        'assets/ml/model.tflite',
        options: options,
      );

      final labelData = await rootBundle.loadString('assets/ml/labels.txt');
      _labels = labelData
          .split('\n')
          .where((l) => l.trim().isNotEmpty)
          .map((l) => l.replaceAll(RegExp(r'^\d+\s*'), ''))
          .toList();
      _isReady = true;
      print('Model loaded successfully with ${delegate.name}. Labels: $_labels');
    } catch (e) {
      print('Error loading model with ${delegate.name}: $e');
      _isReady = false;
      rethrow;
    }
  }

  Uint8List _preprocessImage(File imageFile) {
    final raw = img.decodeImage(imageFile.readAsBytesSync())!;
    final resized = img.copyResize(raw, width: inputSize, height: inputSize);
    var buf = Uint8List(1 * inputSize * inputSize * 3);
    int idx = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final p = resized.getPixel(x, y);
        buf[idx++] = p.r.toInt();
        buf[idx++] = p.g.toInt();
        buf[idx++] = p.b.toInt();
      }
    }
    return buf;
  }

  Future<Map<String, double>> classify(File imageFile) async {
    if (!_isReady || _interpreter == null || _labels == null) {
      throw Exception(
          'Model belum dimuat. Panggil loadModel() terlebih dahulu.');
    }

    final input = await Future(() {
      return _preprocessImage(imageFile).reshape([1, inputSize, inputSize, 3]);
    });

    var output = Uint8List(_labels!.length).reshape([1, _labels!.length]);
    _interpreter!.run(input, output);

    final results = <String, double>{};
    for (int i = 0; i < _labels!.length; i++) {
      results[_labels![i]] = (output[0][i] as int) / 255.0;
    }

    return Map.fromEntries(
        results.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
  }

  /// Benchmark dengan delegate tertentu, return waktu dalam ms
  Future<int> benchmarkWithDelegate(File imageFile) async {
    if (!_isReady || _interpreter == null || _labels == null) {
      throw Exception(
          'Model belum dimuat. Panggil loadModel() terlebih dahulu.');
    }

    final input = await Future(() {
      return _preprocessImage(imageFile).reshape([1, inputSize, inputSize, 3]);
    });

    var output = Uint8List(_labels!.length).reshape([1, _labels!.length]);

    // Warm-up
    _interpreter!.run(input, output);

    // Benchmark (average of 10 runs)
    int total = 0;
    const runs = 10;
    for (int i = 0; i < runs; i++) {
      final sw = Stopwatch()..start();
      _interpreter!.run(input, output);
      sw.stop();
      total += sw.elapsedMilliseconds;
    }

    return total ~/ runs;
  }

  void dispose() {
    _interpreter?.close();
  }
}
