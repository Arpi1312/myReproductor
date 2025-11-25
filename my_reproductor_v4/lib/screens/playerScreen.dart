import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';

class PlayerScreen extends StatefulWidget {
  final Song song;
  final Color? bgColor;
  final AudioPlayer? audioPlayer;  // <-- NUEVO
  final List<Song>? playlist;
  final int? currentIndex;

  const PlayerScreen({
    super.key,
    required this.song,
    this.bgColor,
    this.audioPlayer,  // <-- NUEVO
    this.playlist,
    this.currentIndex,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late AudioPlayer _player;
  late ValueNotifier<Duration> _positionNotifier;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Uint8List? _cachedArtwork;

  late List<Song> _playlist;
  late int _currentIndex;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();

    _playlist = widget.playlist ?? [widget.song];
    _currentIndex = widget.currentIndex ?? 0;

    if (_currentIndex < 0 || _currentIndex >= _playlist.length) {
    _currentIndex = 0;
  }

    // USAR EL PLAYER COMPARTIDO si existe, sino crear uno nuevo
    _player = widget.audioPlayer ?? AudioPlayer();
    _positionNotifier = ValueNotifier(_position);

    // Solo cargar archivo si NO estamos usando el player compartido
    if (widget.audioPlayer == null) {
      _loadForIndex(_currentIndex);
    }

    // Listeners
    _posSub = _player.positionStream.listen((pos) {
      if (!mounted) return;
      _positionNotifier.value = pos;
      setState(() => _position = pos);
    });

    _durSub = _player.durationStream.listen((dur) {
      if (!mounted) return;
      setState(() => _duration = dur ?? Duration.zero);
    });

    _stateSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state.playing);
      
      // cuando termina, pasar a siguiente
      if (state.processingState == ProcessingState.completed) {
        _nextSong();
      }
    });

    _loadArtwork();
  }

  Future<void> _loadForIndex(int index) async {
    if (index < 0 || index >= _playlist.length) return;
    try {
      await _player.setFilePath(_playlist[index].path);
      await _player.play();
    } catch (e) {
      debugPrint('Error cargando: $e');
    }
  }

  Future<void> _loadArtwork() async {
  // Asegúrate de que _currentIndex es válido
  if (_currentIndex < 0 || _currentIndex >= _playlist.length) {
    debugPrint('Invalid _currentIndex: $_currentIndex');
    return;
  }

  try {
    final bytes = await OnAudioQuery().queryArtwork(
      _playlist[_currentIndex].id,
      ArtworkType.AUDIO,
    );
    if (!mounted) return;
    setState(() => _cachedArtwork = bytes);
  } catch (e) {
    debugPrint('Error cargando artwork: $e');
  }
}

  void _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  void _nextSong() async {
    if (_currentIndex < _playlist.length - 1) {
      _currentIndex++;
      try {
        await _player.setFilePath(_playlist[_currentIndex].path);
        await _player.play();
        setState(() => _cachedArtwork = null);
        _loadArtwork();
      } catch (e) {
        debugPrint('Error cargando siguiente: $e');
      }
    }
  }

  void _previousSong() async {
    if (_currentIndex > 0) {
      _currentIndex--;
      try {
        await _player.setFilePath(_playlist[_currentIndex].path);
        await _player.play();
        setState(() => _cachedArtwork = null);
        _loadArtwork();
      } catch (e) {
        debugPrint('Error cargando anterior: $e');
      }
    }
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return "$m:$s";
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _positionNotifier.dispose();
    
    // Solo disposa el player si lo creamos aquí
    if (widget.audioPlayer == null) {
      _player.dispose();
    }
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = _playlist[_currentIndex];

    return Scaffold(
      backgroundColor: widget.bgColor ?? const Color(0xFF2A0000),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Artwork
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _cachedArtwork != null
                  ? Image.memory(
                      _cachedArtwork!,
                      width: 280,
                      height: 280,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.music_note,
                        size: 100,
                        color: Colors.white70,
                      ),
                    ),
            ),
            const SizedBox(height: 40),

            // Título y artista
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    currentSong.nombre,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentSong.artista,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Slider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  ValueListenableBuilder<Duration>(
                    valueListenable: _positionNotifier,
                    builder: (context, position, child) {
                      return Slider(
                        value: position.inSeconds.toDouble(),
                        min: 0,
                        max: _duration.inSeconds.toDouble() > 0
                            ? _duration.inSeconds.toDouble()
                            : 1,
                        onChanged: (value) {
                          _player.seek(Duration(seconds: value.toInt()));
                        },
                        activeColor: Colors.white,
                        inactiveColor: Colors.white24,
                      );
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatTime(_position),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _formatTime(_duration),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Controles
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous, size: 36),
                  color: Colors.white,
                  onPressed: _previousSong,
                ),
                const SizedBox(width: 30),
                IconButton(
                  icon: Icon(
                    _isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_filled,
                    size: 70,
                    color: Colors.white,
                  ),
                  onPressed: _togglePlay,
                ),
                const SizedBox(width: 30),
                IconButton(
                  icon: const Icon(Icons.skip_next, size: 36),
                  color: Colors.white,
                  onPressed: _nextSong,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}