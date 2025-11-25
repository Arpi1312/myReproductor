import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mi_Reproductor_V4/clases/audioControllerClass.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';

class PlayerScreen extends StatefulWidget {
  final Song song;
  final Color? bgColor;
  final List<Song>? playlist;
  final int? currentIndex;

  const PlayerScreen({
    super.key,
    required this.song,
    this.bgColor,
    this.playlist,
    this.currentIndex,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final AudioController _audioController = AudioController();
  late AudioPlayer _player;
  
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Uint8List? _cachedArtwork;
  int _currentIndex = 0;
  
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();
    _player = _audioController.player;
    
    // SOLO cargar playlist si AudioController está vacío
    if (_audioController.playlist.isEmpty) {
      _currentIndex = widget.currentIndex ?? 0;
      _audioController.setPlaylist(
        widget.playlist ?? [widget.song],
        initialIndex: _currentIndex,
        autoPlay: false,
      );
    } else {
      // Ya está reproduciendo - usar el índice actual del controller
      _currentIndex = _audioController.currentIndex;
    }

    _setupListeners();
    _loadArtwork();
  }

  void _setupListeners() {
    _posSub = _player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durSub = _player.durationStream.listen((dur) {
      if (mounted) setState(() => _duration = dur ?? Duration.zero);
    });

    _stateSub = _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _isPlaying = state.playing);
      
      if (state.processingState == ProcessingState.completed) {
        _audioController.next().then((_) {
          if (mounted) {
            setState(() => _currentIndex = _audioController.currentIndex);
            _loadArtwork();
          }
        });
      }
    });
  }

  Future<void> _loadArtwork() async {
    final song = _audioController.currentSong;
    if (song == null) return;

    try {
      final bytes = await OnAudioQuery().queryArtwork(song.id, ArtworkType.AUDIO);
      if (mounted) setState(() => _cachedArtwork = bytes);
    } catch (e) {
      debugPrint('Error loading artwork: $e');
      if (mounted) setState(() => _cachedArtwork = null);
    }
  }

  void _handleNext() {
    _audioController.next().then((_) {
      if (mounted) {
        setState(() {
          _currentIndex = _audioController.currentIndex;
          _cachedArtwork = null;
        });
        _loadArtwork();
      }
    });
  }

  void _handlePrevious() {
    _audioController.previous().then((_) {
      if (mounted) {
        setState(() {
          _currentIndex = _audioController.currentIndex;
          _cachedArtwork = null;
        });
        _loadArtwork();
      }
    });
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = _audioController.currentSong ?? widget.song;

    return Scaffold(
      backgroundColor: widget.bgColor ?? const Color(0xFF2A0000),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 32, color: Colors.white),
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
                  ? Image.memory(_cachedArtwork!, width: 280, height: 280, fit: BoxFit.cover)
                  : Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.music_note, size: 100, color: Colors.white70),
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
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentSong.artista,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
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
                  Slider(
                    value: _position.inSeconds.toDouble(),
                    min: 0,
                    max: _duration.inSeconds.toDouble() > 0 ? _duration.inSeconds.toDouble() : 1,
                    onChanged: (value) => _audioController.seek(Duration(seconds: value.toInt())),
                    activeColor: Colors.white,
                    inactiveColor: Colors.white24,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatTime(_position), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(_formatTime(_duration), style: const TextStyle(color: Colors.white70, fontSize: 12)),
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
                  icon: const Icon(Icons.skip_previous, size: 36, color: Colors.white),
                  onPressed: _handlePrevious,
                ),
                const SizedBox(width: 30),
                IconButton(
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    size: 70,
                    color: Colors.white,
                  ),
                  onPressed: _audioController.togglePlay,
                ),
                const SizedBox(width: 30),
                IconButton(
                  icon: const Icon(Icons.skip_next, size: 36, color: Colors.white),
                  onPressed: _handleNext,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}