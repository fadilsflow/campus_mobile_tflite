import 'package:flutter/material.dart';
import 'pages/classify_page.dart';
import 'pages/realtime_page.dart';
import 'pages/benchmark_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter ML Classifier',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('23090118 - Wahyu Akhmad Fadillah'),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMenuCard(
              context,
              icon: Icons.image_search,
              title: 'Klasifikasi Gambar',
              subtitle: 'Ambil foto dari kamera/galeri dan klasifikasikan',
              color: Colors.deepPurple,
              page: ClassifyPage(),
            ),
            SizedBox(height: 16),
            _buildMenuCard(
              context,
              icon: Icons.videocam,
              title: 'Klasifikasi Real-Time',
              subtitle: 'Stream kamera langsung dengan inferensi real-time',
              color: Colors.teal,
              page: RealtimePage(),
            ),
            SizedBox(height: 16),
            _buildMenuCard(
              context,
              icon: Icons.speed,
              title: 'Benchmark Performa',
              subtitle: 'Bandingkan CPU vs GPU vs NNAPI delegate',
              color: Colors.orange,
              page: BenchmarkPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Widget page,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey),
          ]),
        ),
      ),
    );
  }
}
