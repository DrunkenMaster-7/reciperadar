import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Small sounds and touches that confirm an action happened.
///
/// - Sounds are soft plucked-string notes made for this app
///   (see tools/make_sounds.py). Every action has its own sound.
/// - Sound starts OFF on the web (browsers block it until a tap anyway,
///   and surprise audio on a website is rude) and ON in the phone app.
/// - Haptics run on phones only.
class Cues {
  Cues._();

  static final ValueNotifier<bool> soundOn = ValueNotifier(!kIsWeb);
  static final Map<String, AudioPlayer> _players = {};

  static void tap() => _play('tap', HapticFeedback.selectionClick);
  static void enter() => _play('enter', HapticFeedback.lightImpact);
  static void back() => _play('back', HapticFeedback.selectionClick);
  static void toggle() => _play('toggle', HapticFeedback.selectionClick);

  static void toggleSound() {
    soundOn.value = !soundOn.value;
    if (soundOn.value) toggle(); // confirm with the sound itself
  }

  static Future<void> _play(String name, Future<void> Function() haptic) async {
    if (!kIsWeb) haptic();
    if (!soundOn.value) return;
    try {
      final player = _players.putIfAbsent(name, () => AudioPlayer());
      await player.stop();
      await player.play(AssetSource('sounds/$name.wav'), volume: 0.6);
    } catch (_) {
      // Sound is a bonus. If it fails, the app carries on silently.
    }
  }
}
