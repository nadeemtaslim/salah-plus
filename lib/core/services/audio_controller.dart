import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'native_bridge.dart';

class AudioPlaybackState {
  final String status; // idle, loading, playing, paused, stopped, completed, error
  final String title;
  final String subtitle;
  final String url;
  final String reciterId;
  final int queueIndex;
  final String error;
  final ({String route, String adhanId, String title})? pendingAdhanRoute;
  final int updateProgress;
  final String updateStatus; // idle, downloading, done, error
  final String updateError;

  const AudioPlaybackState({
    this.status = 'idle',
    this.title = '',
    this.subtitle = '',
    this.url = '',
    this.reciterId = 'ar.alafasy',
    this.queueIndex = -1,
    this.error = '',
    this.pendingAdhanRoute,
    this.updateProgress = 0,
    this.updateStatus = 'idle',
    this.updateError = '',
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
    int? queueIndex,
    String? error,
    ({String route, String adhanId, String title})? pendingAdhanRoute,
    bool clearPendingRoute = false,
    int? updateProgress,
    String? updateStatus,
    String? updateError,
  }) =>
      AudioPlaybackState(
        status: status ?? this.status,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        url: url ?? this.url,
        reciterId: reciterId ?? this.reciterId,
        queueIndex: queueIndex ?? this.queueIndex,
        error: error ?? this.error,
        pendingAdhanRoute: clearPendingRoute ? null : (pendingAdhanRoute ?? this.pendingAdhanRoute),
        updateProgress: updateProgress ?? this.updateProgress,
        updateStatus: updateStatus ?? this.updateStatus,
        updateError: updateError ?? this.updateError,
      );
}

class AudioController extends StateNotifier<AudioPlaybackState> {
  StreamSubscription<Map<String, dynamic>>? _sub;

  /// Every reciter & bitrate below has been verified HTTP 200 OK against cdn.islamic.network.
  static const List<({String id, String name, int bitrate})> reciters = [
    (id: 'ar.alafasy', name: 'Mishary Rashid Alafasy', bitrate: 128),
    (id: 'ar.abdurrahmaansudais', name: 'Abdul Rahman Al-Sudais', bitrate: 64),
    (id: 'ar.saoodshuraym', name: 'Saud Al-Shuraim', bitrate: 64),
    (id: 'ar.mahermuaiqly', name: 'Maher Al-Muaiqly', bitrate: 128),
    (id: 'ar.abdulbasitmurattal', name: 'Abdul Basit (Murattal)', bitrate: 64),
    (id: 'ar.minshawi', name: 'Muhammad Siddiq Al-Minshawi', bitrate: 128),
    (id: 'ar.husary', name: 'Mahmoud Khalil Al-Husary', bitrate: 128),
    (id: 'ar.husarymujawwad', name: 'Al-Husary (Mujawwad)', bitrate: 128),
    (id: 'ar.ahmedajamy', name: 'Ahmed Al-Ajamy', bitrate: 128),
    (id: 'ar.hanirifai', name: 'Hani Ar-Rifai', bitrate: 64),
    (id: 'ar.shaatree', name: 'Abu Bakr Ash-Shaatree', bitrate: 128),
    (id: 'ar.abdullahbasfar', name: 'Abdullah Basfar', bitrate: 64),
    (id: 'ar.hudhaify', name: 'Ali Al-Hudhaify', bitrate: 128),
    (id: 'ar.muhammadayyoub', name: 'Muhammad Ayyoub', bitrate: 128),
    (id: 'ar.muhammadjibreel', name: 'Muhammad Jibreel', bitrate: 128),
  ];

  static String ayahUrl(String reciterId, int globalAyahNumber) {
    final rec = reciters.firstWhere((r) => r.id == reciterId, orElse: () => reciters.first);
    return 'https://cdn.islamic.network/quran/audio/${rec.bitrate}/${rec.id}/$globalAyahNumber.mp3';
  }

  AudioController() : super(const AudioPlaybackState()) {
    _sub = NativeBridge.audioEventsStream().listen((event) {
      final st = (event['state'] ?? '').toString();
      if (st == 'open_adhan') {
        state = state.copyWith(
          pendingAdhanRoute: (
            route: (event['route'] ?? '/adhan-player').toString(),
            adhanId: (event['adhanId'] ?? 'adhan_makkah').toString(),
            title: (event['title'] ?? 'Adhan Call to Prayer').toString(),
          ),
        );
        return;
      }
      if (st == 'update_progress') {
        final pct = (event['progress'] is num) ? (event['progress'] as num).toInt() : 0;
        state = state.copyWith(updateStatus: 'downloading', updateProgress: pct, updateError: '');
        return;
      }
      if (st == 'update_done') {
        state = state.copyWith(updateStatus: 'done', updateProgress: 100, updateError: '');
        return;
      }
      if (st == 'update_error') {
        state = state.copyWith(updateStatus: 'error', updateError: (event['error'] ?? 'Download failed').toString());
        return;
      }
      if (st.isNotEmpty) {
        final qIdx = (event['queueIndex'] is num) ? (event['queueIndex'] as num).toInt() : state.queueIndex;
        final nextTitle = (event['title'] ?? '').toString();
        final nextUrl = (event['url'] ?? '').toString();
        state = state.copyWith(
          status: st,
          queueIndex: qIdx,
          title: nextTitle.isNotEmpty ? nextTitle : state.title,
          url: nextUrl.isNotEmpty ? nextUrl : state.url,
          error: (event['error'] ?? '').toString(),
        );
      }
    });
  }

  void clearPendingAdhanRoute() {
    state = state.copyWith(clearPendingRoute: true);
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
      queueIndex: -1,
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

  /// True gapless continuous Quran playback using Android MediaPlayer.setNextMediaPlayer().
  Future<void> playQueue({
    required List<String> urls,
    required List<String> titles,
    int startIndex = 0,
    String subtitle = 'Quran Recitation',
    double speed = 1.0,
  }) async {
    if (urls.isEmpty) return;
    final safeIdx = startIndex.clamp(0, urls.length - 1);
    state = state.copyWith(
      status: 'loading',
      title: titles.length > safeIdx ? titles[safeIdx] : 'Ayah ${safeIdx + 1}',
      subtitle: subtitle,
      url: urls[safeIdx],
      queueIndex: safeIdx,
      error: '',
    );
    final ok = await NativeBridge.playAudioQueue(
      urls: urls,
      titles: titles,
      startIndex: safeIdx,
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
    state = state.copyWith(status: 'stopped', queueIndex: -1, error: '');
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
