import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/classifier_service.dart';

class RealtimePage extends StatefulWidget {
  const RealtimePage({super.key});

  @override
  State<RealtimePage> createState() => _RealtimeState();
}

class _RealtimeState extends State<RealtimePage> {
  CameraController? _camCtrl;
  final _classifier = ClassifierService();
  bool _isProcessing = false;
  Map<String, double>? _results;
  bool _modelLoading = true;
  bool _cameraReady = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _classifier.loadModel();
      setState(() {
        _modelLoading = false;
      });
      await _initCamera();
    } catch (e) {
      setState(() {
        _modelLoading = false;
        _errorMessage = 'Gagal inisialisasi: $e';
      });
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _errorMessage = 'Tidak ada kamera tersedia';
        });
        return;
      }

      _camCtrl = CameraController(
        cameras[0],
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _camCtrl!.initialize();
      setState(() {
        _cameraReady = true;
      });

      // Stream setiap frame untuk klasifikasi (skip frame untuk performa)
      _camCtrl!.startImageStream((CameraImage image) {
        if (!_isProcessing && _classifier.isReady) {
          _isProcessing = true;
          _classifyFrame(image);
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal inisialisasi kamera: $e';
      });
    }
  }

  void _classifyFrame(CameraImage camImg) async {
    try {
      // Convert YUV420 bytes to RGB
      final yuvBytes = _concatenatePlanes(camImg);
      final results = await _classifier.classifyFromCameraImage(
        yuvBytes,
        camImg.width,
        camImg.height,
      );
      if (mounted) {
        setState(() {
          _results = results;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  /// Gabungkan plane YUV420 menjadi satu Uint8List
  Uint8List _concatenatePlanes(CameraImage image) {
    final allBytes = <int>[];
    for (final plane in image.planes) {
      allBytes.addAll(plane.bytes);
    }
    return Uint8List.fromList(allBytes);
  }

  @override
  void dispose() {
    _camCtrl?.stopImageStream();
    _camCtrl?.dispose();
    _classifier.dispose();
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
                  Text('Memuat model...'),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(children: [
                          Icon(Icons.error_outline, color: Colors.red),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(_errorMessage!,
                                style: TextStyle(color: Colors.red.shade800)),
                          ),
                        ]),
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: _cameraReady && _camCtrl != null
                          ? CameraPreview(_camCtrl!)
                          : Center(child: CircularProgressIndicator()),
                    ),
                    if (_results != null)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hasil Klasifikasi',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            ..._results!.entries.map((e) => Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Row(children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(e.key,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                    Expanded(
                                      flex: 7,
                                      child: LinearProgressIndicator(
                                          value: e.value,
                                          minHeight: 10,
                                          backgroundColor: Colors.white24,
                                          borderRadius:
                                              BorderRadius.circular(5)),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                        '${(e.value * 100).toStringAsFixed(1)}%',
                                        style: TextStyle(color: Colors.white)),
                                  ]),
                                )),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }
}
