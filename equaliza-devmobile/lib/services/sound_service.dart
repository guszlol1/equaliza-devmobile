import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
// na web usa web audio; nas outras plataformas, audioplayers
import 'tone_player_io.dart'
    if (dart.library.js_interop) 'tone_player_web.dart';

enum Sfx { tap, correct, wrong, skip }

// efeitos gerados em código, sem arquivos de áudio
class SoundService {
  SoundService(this._ref);

  final Ref _ref;
  final _player = TonePlayer();

  // notas: (frequência em hz, duração em ms)
  static const _notes = <Sfx, List<(double, int)>>{
    Sfx.tap: [(880, 40)],
    Sfx.correct: [(523.25, 90), (659.25, 90), (783.99, 180)],
    Sfx.wrong: [(220, 130), (174.61, 220)],
    Sfx.skip: [(440, 80), (349.23, 120)],
  };

  Future<void> play(Sfx sfx) async {
    if (!_ref.read(settingsProvider).soundOn) return;
    try {
      await _player.play(_notes[sfx]!);
    } catch (error) {
      // falha de áudio não pode travar o jogo
      debugPrint('Falha ao tocar som: $error');
    }
  }

  void dispose() => _player.dispose();
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = SoundService(ref);
  ref.onDispose(service.dispose);
  return service;
});
