import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String kBackendBaseUrl = 'https://YOUR-SERVER-URL.example.com';
const String kAppIdentifier = 'com.dipaksurum.viralclipcut';

void main() {
  runApp(const ViralClipCutApp());
}

class ViralClipCutApp extends StatelessWidget {
  const ViralClipCutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'viralclipcut',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090A10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF2A5F),
          secondary: Color(0xFF00E5FF),
        ),
      ),
      home: const ClipStudioScreen(),
    );
  }
}

class ClipStudioScreen extends StatefulWidget {
  const ClipStudioScreen({super.key});

  @override
  State<ClipStudioScreen> createState() => _ClipStudioScreenState();
}

class _ClipStudioScreenState extends State<ClipStudioScreen> {
  final TextEditingController _urlController = TextEditingController();
  String _aspectRatio = '9:16';
  String _resolution = '4K';
  String _language = 'Marathi';
  bool _isLoading = false;
  String _statusMessage = 'Ready to create clips.';

  Future<void> _generateClip() async {
    final sourceUrl = _urlController.text.trim();
    if (sourceUrl.isEmpty) {
      setState(() {
        _statusMessage = 'कृपया आधी व्हिडिओ किंवा स्ट्रीम लिंक टाका.';
      });
      return;
    }

    if (kBackendBaseUrl.contains('YOUR-SERVER-URL')) {
      setState(() {
        _statusMessage =
            'सर्व्हरचा https:// URL अजून जोडलेला नाही. सर्व्हर डिप्लॉय झाल्यावर kBackendBaseUrl अपडेट करा.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'सर्व्हरशी संपर्क साधत आहे...';
    });

    try {
      final response = await http.post(
        Uri.parse('$kBackendBaseUrl/api/clip'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'source_url': sourceUrl,
          'aspect_ratio': _aspectRatio,
          'resolution': _resolution,
          'language': _language,
          'app_id': kAppIdentifier,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() {
          _statusMessage = 'विनंती स्वीकारली गेली: ${response.body}';
        });
      } else {
        setState(() {
          _statusMessage = 'सर्व्हर प्रतिसाद (${response.statusCode}): ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'कनेक्शन एरर: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('viralclipcut'),
        backgroundColor: const Color(0xFF11131D),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              '9:16 & 4K Clip Generator',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'ID: $kAppIdentifier',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Video or Stream URL',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _aspectRatio,
                    decoration: const InputDecoration(
                      labelText: 'Format',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: '9:16', child: Text('9:16')),
                      DropdownMenuItem(value: '16:9', child: Text('16:9')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _aspectRatio = val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _resolution,
                    decoration: const InputDecoration(
                      labelText: 'Quality',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: '4K', child: Text('4K')),
                      DropdownMenuItem(value: '1080p', child: Text('1080p')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _resolution = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _language,
              decoration: const InputDecoration(
                labelText: 'Caption Language',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Marathi', child: Text('मराठी (Marathi)')),
                DropdownMenuItem(value: 'Hindi', child: Text('हिंदी (Hindi)')),
                DropdownMenuItem(value: 'English', child: Text('English')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _language = val);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _generateClip,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Generate Clip'),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF151824),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Text(_statusMessage),
            ),
          ],
        ),
      ),
    );
  }
}
