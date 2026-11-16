import 'dart:js_interop';
import 'dart:math';

import 'package:web/web.dart' as web;

// web: toca as notas com osciladores da web audio api
class TonePlayer {
  web.AudioContext? _context;

  Future<void> play(List<(double, int)> notes) async {
    final context = _context ??= web.AudioContext();
    // o navegador só libera áudio depois de uma interação
    if (context.state == 'suspended') await context.resume().toDart;

    var start = context.currentTime;
    for (final (frequency, ms) in notes) {
      final duration = ms / 1000;
      final fade = min(0.02, duration / 3);
      final oscillator = context.createOscillator()
        ..type = 'sine'
        ..frequency.value = frequency;
      // fade curto para evitar estalos
      final gain = context.createGain();
      gain.gain
        ..setValueAtTime(0, start)
        ..linearRampToValueAtTime(0.25, start + fade)
        ..setValueAtTime(0.25, start + duration - fade)
        ..linearRampToValueAtTime(0, start + duration);
      oscillator.connect(gain);
      gain.connect(context.destination);
      oscillator
        ..start(start)
        ..stop(start + duration);
      start += duration;
    }
  }

  void dispose() {
    _context?.close();
    _context = null;
  }
}
