import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

// fora da web: gera um wav em memória e toca com audioplayers
class TonePlayer {
  final _player = AudioPlayer();
  final _cache = <String, Uint8List>{};

  Future<void> play(List<(double, int)> notes) async {
    final bytes = _cache[notes.toString()] ??= _wav(notes);
    await _player.stop();
    await _player.play(BytesSource(bytes, mimeType: 'audio/wav'), volume: 0.5);
  }

  static Uint8List _wav(List<(double, int)> notes) {
    const rate = 22050;
    final samples = <int>[];
    for (final (freq, ms) in notes) {
      final n = rate * ms ~/ 1000;
      for (var i = 0; i < n; i++) {
        // fade curto para evitar estalos
        final envelope = min(1.0, min(i, n - i) / (rate * 0.008));
        final v = sin(2 * pi * freq * i / rate) * envelope * 0.6;
        samples.add((v * 32767).round());
      }
    }
    final data = ByteData(44 + samples.length * 2);
    void text(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        data.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    text(0, 'RIFF');
    data.setUint32(4, 36 + samples.length * 2, Endian.little);
    text(8, 'WAVE');
    text(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little); // pcm
    data.setUint16(22, 1, Endian.little); // mono
    data.setUint32(24, rate, Endian.little);
    data.setUint32(28, rate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    text(36, 'data');
    data.setUint32(40, samples.length * 2, Endian.little);
    for (var i = 0; i < samples.length; i++) {
      data.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return data.buffer.asUint8List();
  }

  void dispose() => _player.dispose();
}
