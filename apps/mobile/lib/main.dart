import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const CivicLensApp());
}

class CivicLensApp extends StatelessWidget {
  const CivicLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CivicLens',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _baseUrlController = TextEditingController(text: 'http://10.0.2.2:3001');
  final _titleController = TextEditingController(text: 'Bus Stop A');
  final _latController = TextEditingController(text: '35.681236');
  final _lonController = TextEditingController(text: '139.767125');
  final _radiusController = TextEditingController(text: '100');
  final _commentController = TextEditingController(text: '案内板の横に時刻表あり');

  List<Map<String, dynamic>> _nearbyAnchors = [];
  List<Map<String, dynamic>> _comments = [];
  String? _selectedAnchorId;
  String _status = 'Ready';
  bool _isLoading = false;

  Future<void> _createAnchor() async {
    await _runTask(() async {
      final response = await http.post(
        Uri.parse('${_baseUrlController.text}/anchors'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': _titleController.text,
          'lat': double.tryParse(_latController.text),
          'lon': double.tryParse(_lonController.text),
        }),
      );

      _ensureOk(response);
      final anchor = jsonDecode(response.body) as Map<String, dynamic>;
      setState(() {
        _selectedAnchorId = anchor['id'] as String;
        _status = 'Anchor created: ${anchor['id']}';
      });
    });
  }

  Future<void> _loadNearby() async {
    await _runTask(() async {
      final lat = _latController.text;
      final lon = _lonController.text;
      final radius = _radiusController.text;

      final response = await http.get(
        Uri.parse('${_baseUrlController.text}/anchors/nearby?lat=$lat&lon=$lon&radius=$radius'),
      );

      _ensureOk(response);
      final list = (jsonDecode(response.body) as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();

      setState(() {
        _nearbyAnchors = list;
        if (_selectedAnchorId == null && list.isNotEmpty) {
          _selectedAnchorId = list.first['id'] as String;
        }
        _status = 'Nearby loaded: ${list.length}';
      });
    });
  }

  Future<void> _createComment() async {
    if (_selectedAnchorId == null || _selectedAnchorId!.isEmpty) {
      setState(() {
        _status = 'Select an anchor first';
      });
      return;
    }

    await _runTask(() async {
      final response = await http.post(
        Uri.parse('${_baseUrlController.text}/comments'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'anchorId': _selectedAnchorId,
          'text': _commentController.text,
        }),
      );

      _ensureOk(response);
      setState(() {
        _status = 'Comment created';
      });
      await _loadComments();
    });
  }

  Future<void> _loadComments() async {
    if (_selectedAnchorId == null || _selectedAnchorId!.isEmpty) {
      setState(() {
        _status = 'Select an anchor first';
      });
      return;
    }

    await _runTask(() async {
      final response = await http.get(
        Uri.parse('${_baseUrlController.text}/anchors/$_selectedAnchorId/comments'),
      );

      _ensureOk(response);
      final list = (jsonDecode(response.body) as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();

      setState(() {
        _comments = list;
        _status = 'Comments loaded: ${list.length}';
      });
    });
  }

  Future<void> _runTask(Future<void> Function() task) async {
    try {
      setState(() {
        _isLoading = true;
      });
      await task();
    } catch (error) {
      setState(() {
        _status = 'Error: $error';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _ensureOk(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _titleController.dispose();
    _latController.dispose();
    _lonController.dispose();
    _radiusController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CivicLens MVP (Flutter)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _baseUrlController,
              decoration: const InputDecoration(labelText: 'API Base URL'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Anchor title'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _isLoading ? null : _createAnchor, child: const Text('Create')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Lat'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lonController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Lon'),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _radiusController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Radius'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _isLoading ? null : _loadNearby, child: const Text('Nearby')),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedAnchorId,
              items: _nearbyAnchors
                  .map(
                    (anchor) => DropdownMenuItem<String>(
                      value: anchor['id'] as String,
                      child: Text('${anchor['title']} (${anchor['id']})'),
                    ),
                  )
                  .toList(),
              hint: const Text('Select nearby anchor'),
              onChanged: (value) {
                setState(() {
                  _selectedAnchorId = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(labelText: 'Comment'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _isLoading ? null : _createComment, child: const Text('Post')),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _isLoading ? null : _loadComments, child: const Text('Load comments')),
            const SizedBox(height: 16),
            Text('Status: $_status'),
            const SizedBox(height: 12),
            const Text('Comments', style: TextStyle(fontWeight: FontWeight.bold)),
            ..._comments.map((comment) => ListTile(
                  dense: true,
                  title: Text(comment['text'] as String? ?? ''),
                  subtitle: Text(comment['createdAt'] as String? ?? ''),
                )),
          ],
        ),
      ),
    );
  }
}
