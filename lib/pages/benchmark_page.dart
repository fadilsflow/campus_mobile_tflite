import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/classifier_with_delegate.dart';

class BenchmarkPage extends StatefulWidget {
  const BenchmarkPage({super.key});

  @override
  State<BenchmarkPage> createState() => _BenchmarkPageState();
}

class _BenchmarkPageState extends State<BenchmarkPage> {
  final _classifierCPU = ClassifierWithDelegate();
  final _classifierGPU = ClassifierWithDelegate();
  final _classifierNNAPI = ClassifierWithDelegate();
  final _picker = ImagePicker();

  File? _selectedImage;
  bool _modelLoading = true;
  bool _isBenchmarking = false;
  Map<String, int> _benchmarkResults = {};
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initModels();
  }

  Future<void> _initModels() async {
    try {
      // Load semua model secara paralel
      await Future.wait([
        _classifierCPU.loadModel(delegate: DelegateType.cpu),
        _classifierGPU.loadModel(delegate: DelegateType.gpu),
        _classifierNNAPI.loadModel(delegate: DelegateType.nnapi),
      ]);
      setState(() {
        _modelLoading = false;
      });
    } catch (e) {
      setState(() {
        _modelLoading = false;
        _errorMessage = 'Gagal memuat model: $e';
      });
    }
  }

  Future<void> _pickAndBenchmark() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      _selectedImage = File(picked.path);
      _isBenchmarking = true;
      _benchmarkResults = {};
      _errorMessage = null;
    });

    try {
      final results = <String, int>{};

      // Benchmark CPU
      await _classifierCPU.loadModel(delegate: DelegateType.cpu);
      results['CPU (4 threads)'] =
          await _classifierCPU.benchmarkWithDelegate(_selectedImage!);

      // Benchmark GPU (jika didukung)
      try {
        await _classifierGPU.loadModel(delegate: DelegateType.gpu);
        results['GPU Delegate'] =
            await _classifierGPU.benchmarkWithDelegate(_selectedImage!);
      } catch (e) {
        results['GPU Delegate'] = -1; // Tidak didukung
      }

      // Benchmark NNAPI (jika didukung)
      try {
        await _classifierNNAPI.loadModel(delegate: DelegateType.nnapi);
        results['NNAPI'] =
            await _classifierNNAPI.benchmarkWithDelegate(_selectedImage!);
      } catch (e) {
        results['NNAPI'] = -1; // Tidak didukung
      }

      setState(() {
        _benchmarkResults = results;
        _isBenchmarking = false;
      });
    } catch (e) {
      setState(() {
        _isBenchmarking = false;
        _errorMessage = 'Benchmark gagal: $e';
      });
    }
  }

  @override
  void dispose() {
    _classifierCPU.dispose();
    _classifierGPU.dispose();
    _classifierNNAPI.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('23090118 - Wahyu Akhmad Fadillah')),
      body: _modelLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat model untuk benchmark...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(children: [
                if (_errorMessage != null)
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 12),
                        Expanded(child: Text(_errorMessage!,
                            style: TextStyle(color: Colors.red.shade800))),
                      ]),
                    ),
                  ),
                SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Petunjuk',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 8),
                        Text(
                            'Pilih gambar untuk menjalankan benchmark inferensi '
                            'pada berbagai delegate (CPU, GPU, NNAPI). '
                            'Waktu dihitung rata-rata dari 10 kali inferensi.'),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed:
                      _isBenchmarking ? null : _pickAndBenchmark,
                  icon: Icon(_isBenchmarking ? Icons.hourglass_top : Icons.speed),
                  label: Text(_isBenchmarking
                      ? 'Menjalankan Benchmark...'
                      : 'Pilih Gambar & Benchmark'),
                ),
                SizedBox(height: 24),
                if (_selectedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(_selectedImage!,
                        height: 200, fit: BoxFit.cover),
                  ),
                SizedBox(height: 20),
                if (_benchmarkResults.isNotEmpty)
                  ..._benchmarkResults.entries.map((e) {
                    final isSupported = e.value >= 0;
                    final color = isSupported
                        ? (e.value <= 20
                            ? Colors.green
                            : e.value <= 50
                                ? Colors.orange
                                : Colors.red)
                        : Colors.grey;
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(children: [
                          Icon(
                            isSupported ? Icons.check_circle : Icons.cancel,
                            color: color,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(e.key,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 16)),
                          ),
                          Text(
                            isSupported
                                ? '${e.value} ms'
                                : 'Tidak didukung',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: color),
                          ),
                        ]),
                      ),
                    );
                  }),
                SizedBox(height: 16),
                if (_benchmarkResults.isNotEmpty)
                  Card(
                    color: Colors.deepPurple.shade50,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Target Performa:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text('• CPU:  30-100ms per frame'),
                          Text('• GPU:  5-20ms per frame'),
                          Text('• NNAPI: 3-15ms per frame'),
                        ],
                      ),
                    ),
                  ),
              ]),
            ),
    );
  }
}
