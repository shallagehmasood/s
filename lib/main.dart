import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'سیگنال‌ها', home: SignalScreen());
  }
}

class SignalScreen extends StatefulWidget {
  @override
  _SignalScreenState createState() => _SignalScreenState();
}

class _SignalScreenState extends State<SignalScreen> {
  late IOWebSocketChannel channel;
  final List<Map<String, dynamic>> _signals = [];

  @override
  void initState() {
    super.initState();
    // 🔌 بدون توکن
    channel = IOWebSocketChannel.connect(
      Uri.parse('ws://178.63.171.244:8000/ws'),
    );
    channel.stream.listen((message) {
      final data = jsonDecode(message as String);
      if (data['type'] == 'signal') {
        setState(() {
          _signals.insert(0, data); // جدیدترین بالا
        });
      }
    });
  }

  @override
  void dispose() {
    channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سیگنال‌های جدید')),
      body: _signals.isEmpty
          ? const Center(child: Text('در انتظار...'))
          : ListView.builder(
              itemCount: _signals.length,
              itemBuilder: (context, index) {
                final item = _signals[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      // تصویر
                      Image.memory(
                        base64Decode(item['image_base64']),
                        height: 200,
                        fit: BoxFit.contain,
                      ),
                      // نام فایل زیر تصویر
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          item['filename'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
