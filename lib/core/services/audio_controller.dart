import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'native_bridge.dart';

class AudioPlaybackState {
  final String status; // idle, loading, playing, paused, stopped, completed, error
  final String title;
  final String subtitle;
  final String url;
  final String reciterId;
  final String error;

  const AudioPlaybackState({
    this.status = 'idle',
    this.title = '',
    this.subtitle = '',
    this.url = '',
    this.reciterId = 'ar.alafasy',
    this.error = '',
  });

  bool get isVisible => status != 'idle' && status != 'stopped';
  bool get isPlaying => status == 'playing';
  bool get isLoading => status == 'loading';

  AudioPlaybackState copyWith({
    String? status,
    String? title,
    String? subtitle,
    String? url,
    String? reciterId,
    String? error,
  }) =>
      AudioPlaybackState(
        status: status ?? this.status,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        url: url ?? this.url,
        reciterId: reciterId ?? this.reciterId,
        error: error ?? this.error,
      );
}

class AudioController extends StateNotifier<AudioPlaybackState> {
  StreamSubscription<Map<String, dynamic>>? _sub;

  static const List<({String id, String name})> reciters = [
    (id: 'ar.alafasy', name: 'Mishary Rashid Alafasy'),
    (id: 'ar.abdurrahmaansudais', name: 'Abdul Rahman Al-Sudais'),
    (id: 'ar.mahermuaiqly', name: 'Maher Al-Muaiqly'),
    (id: 'ar.abdulbasitmurattal', name: 'Abdul Basit (Murattal)'),
    (id: 'ar.minshawi', name: 'Muhammad Siddiq Al-Minshawi'),
    (id: 'ar.husary', name: 'Mahmoud Khalil Al-Husary'),
    (id: 'ar.saoodshuraym', name: 'Saud Al-Shuraim'),
    (id: 'ar.ahmedajamy', name: 'Ahmed Al-Ajamy'),
    (id: 'ar.hanirifai', name: 'Hani Ar-Rifai'),
    (id: 'ar.shaatree', name: 'Abu Bakr Ash-Shaatree'),
  ];

  AudioController() : super(const AudioPlaybackState()) {
    _sub = NativeBridge.audioEventsStream().listen((event) {
      final st = (event['state'] ?? '').toString();
      if (st.isNotEmpty) {
        state = state.copyWith(
          status: st,
          error: (event['error'] ?? '').toString(),
        );
      }
    });
  }

  void setReciter(String id) {
    state = state.copyWith(reciterId: id);
  }

  String reciterName([String? id]) {
    final target = id ?? state.reciterId;
    return reciters
        .firstWhere((r) => r.id == target, orElse: () => reciters.first)
        .name;
  }

  Future<void> play({
    required String url,
    required String title,
    String subtitle = '',
    double speed = 1.0,
  }) async {
    state = state.copyWith(
      status: 'loading',
      title: title,
      subtitle: subtitle,
      url: url,
      error: '',
    );
    final ok = await NativeBridge.playAudio(
      url: url,
      title: title,
      subtitle: subtitle,
      speed: speed,
    );
    if (!ok) {
      state = state.copyWith(
        status: 'error',
        error: 'Audio playback requires an Android device.',
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await NativeBridge.pauseAudio();
      state = state.copyWith(status: 'paused');
    } else if (state.status == 'paused') {
      await NativeBridge.resumeAudio();
      state = state.copyWith(status: 'playing');
    } else if (state.url.isNotEmpty) {
      await play(url: state.url, title: state.title, subtitle: state.subtitle);
    }
  }

  Future<void> stop() async {
    await NativeBridge.stopAudio();
    state = state.copyWith(status: 'stopped', error: '');
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final audioControllerProvider =
    StateNotifierProvider<AudioController, AudioPlaybackState>((ref) {
  return AudioController();
});
