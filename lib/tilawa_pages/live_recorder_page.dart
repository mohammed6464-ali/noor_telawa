import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

class LiveRecorderPage extends StatefulWidget {
  const LiveRecorderPage({super.key});

  @override
  State<LiveRecorderPage> createState() => _LiveRecorderPageState();
}

class _LiveRecorderPageState extends State<LiveRecorderPage> {
  // ================= Recorder =================
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();

  bool _isReady = false;
  bool _isRecording = false;
  bool _isProcessing = false;

  Timer? _chunkTimer;
  int _chunkCount = 0;

  static const Duration chunkDuration = Duration(seconds: 2);

  String? _currentFilePath;
  String _liveText = '';

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  // ================= INIT =================
  Future<void> _initRecorder() async {
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) return;

    await _recorder.openRecorder();

    setState(() => _isReady = true);
  }

  // ================= START =================
  Future<void> startLive() async {
    if (!_isReady || _isRecording) return;

    _chunkCount = 0;
    _liveText = '';

    await _startNewRecording();

    _chunkTimer?.cancel();
    _chunkTimer = Timer.periodic(chunkDuration, (_) async {
      await _emitChunk();
    });

    setState(() => _isRecording = true);
  }

  // ================= START NEW RECORD =================
  Future<void> _startNewRecording() async {
    final dir = await getTemporaryDirectory();
    _currentFilePath =
        '${dir.path}/chunk_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _recorder.startRecorder(
      toFile: _currentFilePath,
      codec: Codec.pcm16WAV,
      sampleRate: 16000,
      numChannels: 1,
    );
  }

  // ================= EMIT CHUNK =================
  Future<void> _emitChunk() async {
    if (!_isRecording || _isProcessing) return;

    _isProcessing = true;

    await _recorder.stopRecorder();

    final file = File(_currentFilePath!);
    final sizeKB = await file.length() ~/ 1024;

    _chunkCount++;

    // 🔹 Fake Whisper (محاكاة)
    final text = await fakeWhisper(file);

    if (mounted) {
      setState(() {
        _liveText = text;
      });
    }

    debugPrint('Chunk #$_chunkCount | ${sizeKB} KB');

    // نبدأ تسجيل جديد
    await _startNewRecording();

    _isProcessing = false;
  }

  // ================= STOP =================
  Future<void> stopLive() async {
    if (!_isRecording) return;

    _chunkTimer?.cancel();
    _chunkTimer = null;

    await _recorder.stopRecorder();

    setState(() => _isRecording = false);
  }

  // ================= Fake Whisper =================
  Future<String> fakeWhisper(File wavFile) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final size = await wavFile.length();
    return '🟢 تم التقاط تلاوة (${size ~/ 1024} KB)';
  }

  @override
  void dispose() {
    _chunkTimer?.cancel();
    _recorder.closeRecorder();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Recording (Chunks)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isReady ? 'جاهز للتسجيل' : 'بيجهز الميكروفون...',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_isRecording ? '🎙️ Recording...' : '⏸️ Stopped'),
                  const SizedBox(height: 8),
                  Text('Chunks emitted: $_chunkCount'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'النص المباشر:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: Text(
                _liveText.isEmpty ? '— في انتظار التلاوة —' : _liveText,
                style: const TextStyle(fontSize: 14),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        (_isReady && !_isRecording) ? startLive : null,
                    icon: const Icon(Icons.mic),
                    label: const Text('ابدأ لايف'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRecording ? stopLive : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('إيقاف'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Text(
              'PCM16 WAV • Mono • 16kHz\n'
              'Chunk كل 2 ثانية — جاهز لتشغيل Whisper الحقيقي.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
