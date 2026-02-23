// lib/game/sound_manager.dart
//
// Generates classic 8-bit Mario-style sounds entirely in Dart as PCM WAV bytes,
// then plays them with audioplayers BytesSource — no asset files needed.

import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;
  SoundManager._internal();

  bool _enabled = true;
  bool _musicEnabled = true;

  // Pool of players for overlapping sounds
  final List<AudioPlayer> _pool = [];
  AudioPlayer? _musicPlayer;
  bool _musicPlaying = false;

  static const int _sampleRate = 22050;

  bool get soundEnabled => _enabled;
  bool get musicEnabled => _musicEnabled;

  void toggleSound() => _enabled = !_enabled;
  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    if (!_musicEnabled) stopMusic();
  }

  // ── Public sound triggers ────────────────────────────────────────────────────

  Future<void> playJump() => _play(_generateJump());
  Future<void> playCoin() => _play(_generateCoin());
  Future<void> playDeath() => _play(_generateDeath());
  Future<void> playPowerUp() => _play(_generatePowerUp());
  Future<void> playStomp() => _play(_generateStomp());
  Future<void> playBrickBreak() => _play(_generateBrickBreak());
  Future<void> playLevelComplete() => _play(_generateLevelComplete());
  Future<void> playGameOver() => _play(_generateGameOver());
  Future<void> playFlagpole() => _play(_generateFlagpole());

  Future<void> startMusic() async {
    if (!_musicEnabled || _musicPlaying) return;
    _musicPlaying = true;
    _musicPlayer ??= AudioPlayer();
    final wav = _buildWavBytes(_generateBackgroundMusic());
    await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
    await _musicPlayer!.play(BytesSource(wav));
  }

  Future<void> stopMusic() async {
    _musicPlaying = false;
    await _musicPlayer?.stop();
  }

  Future<void> pauseMusic() => _musicPlayer?.pause() ?? Future.value();
  Future<void> resumeMusic() async {
    if (_musicEnabled && _musicPlaying) {
      await _musicPlayer?.resume();
    }
  }

  Future<void> dispose() async {
    for (final p in _pool) {
      await p.dispose();
    }
    _pool.clear();
    await _musicPlayer?.dispose();
  }

  // ── Playback helper ──────────────────────────────────────────────────────────

  Future<void> _play(List<double> samples) async {
    if (!_enabled) return;
    final wav = _buildWavBytes(samples);
    final player = AudioPlayer();
    _pool.add(player);
    await player.play(BytesSource(wav));
    player.onPlayerComplete.listen((_) {
      player.dispose();
      _pool.remove(player);
    });
  }

  // ── WAV builder ──────────────────────────────────────────────────────────────

  Uint8List _buildWavBytes(List<double> samples) {
    final pcm = Int16List(samples.length);
    for (int i = 0; i < samples.length; i++) {
      pcm[i] = (samples[i].clamp(-1.0, 1.0) * 32767).round();
    }

    final byteData = pcm.buffer.asUint8List();
    final dataSize = byteData.length;
    final fileSize = 36 + dataSize;

    final header = ByteData(44);
    // RIFF header
    header.setUint8(0, 0x52); header.setUint8(1, 0x49);
    header.setUint8(2, 0x46); header.setUint8(3, 0x46); // "RIFF"
    header.setUint32(4, fileSize, Endian.little);
    header.setUint8(8, 0x57); header.setUint8(9, 0x41);
    header.setUint8(10, 0x56); header.setUint8(11, 0x45); // "WAVE"
    // fmt chunk
    header.setUint8(12, 0x66); header.setUint8(13, 0x6D);
    header.setUint8(14, 0x74); header.setUint8(15, 0x20); // "fmt "
    header.setUint32(16, 16, Endian.little); // chunk size
    header.setUint16(20, 1, Endian.little);  // PCM
    header.setUint16(22, 1, Endian.little);  // mono
    header.setUint32(24, _sampleRate, Endian.little);
    header.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
    header.setUint16(32, 2, Endian.little);  // block align
    header.setUint16(34, 16, Endian.little); // bits per sample
    // data chunk
    header.setUint8(36, 0x64); header.setUint8(37, 0x61);
    header.setUint8(38, 0x74); header.setUint8(39, 0x61); // "data"
    header.setUint32(40, dataSize, Endian.little);

    final result = Uint8List(44 + dataSize);
    result.setRange(0, 44, header.buffer.asUint8List());
    result.setRange(44, 44 + dataSize, byteData);
    return result;
  }

  // ── Sound synthesizers ───────────────────────────────────────────────────────

  // Square wave oscillator
  List<double> _square(double freq, double dur,
      {double vol = 0.5, double duty = 0.5}) {
    final n = (dur * _sampleRate).round();
    return List.generate(n, (i) {
      final t = i / _sampleRate;
      final phase = (t * freq) % 1.0;
      return (phase < duty ? vol : -vol) *
          _envelope(i, n, attack: 0.01, decay: 0.1, sustain: 0.7, release: 0.15);
    });
  }

  // Noise generator
  List<double> _noise(double dur, {double vol = 0.4}) {
    final n = (dur * _sampleRate).round();
    final rng = Random();
    return List.generate(
        n,
        (i) =>
            (rng.nextDouble() * 2 - 1) *
            vol *
            _envelope(i, n, attack: 0.0, decay: 0.3, sustain: 0.0, release: 0.0));
  }

  // Triangle wave
  List<double> _triangle(double freq, double dur, {double vol = 0.5}) {
    final n = (dur * _sampleRate).round();
    return List.generate(n, (i) {
      final t = i / _sampleRate;
      final phase = (t * freq) % 1.0;
      final s = phase < 0.5 ? phase * 4 - 1 : 3 - phase * 4;
      return s * vol * _envelope(i, n, attack: 0.01, decay: 0.05, sustain: 0.8, release: 0.1);
    });
  }

  // Frequency sweep (for jumps, power-ups)
  List<double> _sweep(double startFreq, double endFreq, double dur,
      {double vol = 0.5, String wave = 'square'}) {
    final n = (dur * _sampleRate).round();
    double phase = 0.0;
    return List.generate(n, (i) {
      final t = i / n;
      final freq = startFreq + (endFreq - startFreq) * t;
      phase += freq / _sampleRate;
      final s = wave == 'square'
          ? ((phase % 1.0) < 0.5 ? 1.0 : -1.0)
          : (phase % 1.0) < 0.5
              ? (phase % 1.0) * 4 - 1
              : 3 - (phase % 1.0) * 4;
      return s *
          vol *
          _envelope(i, n, attack: 0.0, decay: 0.1, sustain: 0.8, release: 0.1);
    });
  }

  // Mix multiple sample arrays
  List<double> _mix(List<List<double>> parts) {
    if (parts.isEmpty) return [];
    final len = parts.map((p) => p.length).reduce(max);
    final out = List<double>.filled(len, 0.0);
    for (final part in parts) {
      for (int i = 0; i < part.length; i++) {
        out[i] += part[i];
      }
    }
    // Normalize
    double peak = out.map((x) => x.abs()).reduce(max);
    if (peak > 0.95) {
      for (int i = 0; i < out.length; i++) out[i] = out[i] / peak * 0.95;
    }
    return out;
  }

  // Sequence: play parts one after another
  List<double> _seq(List<List<double>> parts) {
    final List<double> out = [];
    for (final p in parts) out.addAll(p);
    return out;
  }

  // ADSR envelope
  double _envelope(int i, int n,
      {required double attack,
      required double decay,
      required double sustain,
      required double release}) {
    final t = i / n;
    if (t < attack) return t / attack;
    if (t < attack + decay) return 1.0 - (1.0 - sustain) * (t - attack) / decay;
    if (t < 1.0 - release) return sustain;
    return sustain * (1.0 - (t - (1.0 - release)) / release);
  }

  // Silence
  List<double> _silence(double dur) =>
      List.filled((dur * _sampleRate).round(), 0.0);

  // ── Specific sounds ──────────────────────────────────────────────────────────

  List<double> _generateJump() =>
      _sweep(300, 900, 0.12, vol: 0.6, wave: 'square');

  List<double> _generateCoin() => _seq([
        _square(1046, 0.06, vol: 0.55),
        _square(1318, 0.12, vol: 0.55),
      ]);

  List<double> _generateStomp() => _mix([
        _sweep(400, 120, 0.08, vol: 0.5),
        _noise(0.08, vol: 0.3),
      ]);

  List<double> _generateBrickBreak() => _mix([
        _noise(0.12, vol: 0.5),
        _sweep(300, 100, 0.12, vol: 0.3),
      ]);

  List<double> _generatePowerUp() => _seq([
        _square(523, 0.08), _square(659, 0.08),
        _square(784, 0.08), _square(1046, 0.16),
      ]);

  List<double> _generateDeath() => _seq([
        _sweep(600, 200, 0.15, vol: 0.5),
        _silence(0.05),
        _sweep(500, 100, 0.3, vol: 0.5),
      ]);

  List<double> _generateLevelComplete() => _seq([
        _square(523, 0.1), _square(659, 0.1), _square(784, 0.1),
        _square(1046, 0.1), _square(784, 0.1), _square(1046, 0.25),
        _silence(0.05),
        _square(1046, 0.05), _square(1046, 0.05), _square(1046, 0.05),
        _square(1046, 0.35),
      ]);

  List<double> _generateGameOver() => _seq([
        _square(493, 0.2), _square(392, 0.2), _square(349, 0.2),
        _silence(0.1),
        _square(293, 0.5),
      ]);

  List<double> _generateFlagpole() => _seq([
        _triangle(784, 0.05), _triangle(880, 0.05),
        _triangle(988, 0.05), _triangle(1046, 0.05),
        _triangle(1175, 0.05), _triangle(1318, 0.05),
        _triangle(1047, 0.4),
      ]);

  // Simple loopable background "music" — classic Mario-ish arpeggio pattern
  List<double> _generateBackgroundMusic() {
    // C major chord arpeggios at upbeat tempo
    final notes = [
      523.0, 659.0, 784.0, 1046.0, 784.0, 659.0, // C-E-G-C'-G-E
      523.0, 659.0, 784.0, 1046.0, 784.0, 659.0,
      698.0, 880.0, 1046.0, 1175.0, 1046.0, 880.0, // F-A-C'-D'-C'-A
      698.0, 880.0, 1046.0, 1175.0, 1046.0, 880.0,
      784.0, 988.0, 1175.0, 1318.0, 1175.0, 988.0, // G-B-D'-E'-D'-B
      784.0, 988.0, 1175.0, 1318.0, 1175.0, 988.0,
      523.0, 659.0, 784.0, 1046.0, 1318.0, 1046.0, // C arpegg up
      784.0, 659.0, 523.0, 392.0, 523.0, 659.0,
    ];

    final List<double> out = [];
    const noteDur = 0.1; // 100ms per note → 120 BPM 16th notes
    for (final freq in notes) {
      out.addAll(_square(freq, noteDur, vol: 0.28, duty: 0.25));
    }
    return out;
  }
}
