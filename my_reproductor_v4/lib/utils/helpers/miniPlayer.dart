import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';
import 'package:mi_Reproductor_V4/screens/playerScreen.dart';

class MiniPlayer extends StatefulWidget {
  final String? songName;
  final String? artist;
  final String? filePath;
  final String? artworkPath;
  final Song? song;
  final Color? bgColor;
  final List<Song>? playlist;
  final int? playlistIndex;

  const MiniPlayer({
    super.key,
    this.songName,
    this.artist,
    this.filePath,
    this.artworkPath,
    this.song,
    this.bgColor,
    this.playlist,
    this.playlistIndex,
  });

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  late AudioPlayer _player;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _load();
    _player.positionStream.listen((pos) {
      setState(() => _position = pos);
    });
    _player.durationStream.listen((dur) {
      setState(() => _duration = dur ?? Duration.zero);
    });
    _player.playerStateStream.listen((state) {
      setState(() {
        _isPlaying = state.playing;
      });
    });
  }

  @override
  void didUpdateWidget(MiniPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filePath != oldWidget.filePath && widget.filePath != null) {
      _load();
    }
  }

  Future<void> _load() async {
    if (widget.filePath != null) {
      try {
        await _player.setFilePath(widget.filePath!);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    if (widget.filePath == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () {
        if (widget.song != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PlayerScreen(
                song: widget.song!,
                bgColor: widget.bgColor,
                audioPlayer: _player,  // <-- PASAR EL PLAYER COMPARTIDO
                playlist: widget.playlist,
                currentIndex: widget.playlistIndex,
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            // Info de la canción
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.songName ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.artist ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        _formatTime(_position),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _position.inSeconds.toDouble(),
                          min: 0,
                          max: _duration.inSeconds.toDouble() > 0
                              ? _duration.inSeconds.toDouble()
                              : 1,
                          onChanged: (value) {
                            _player.seek(Duration(seconds: value.toInt()));
                          },
                          activeColor: Colors.white,
                          inactiveColor: Colors.white24,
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
            // Botón play/pause
            IconButton(
              icon: Icon(
                _isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
                color: Colors.white,
                size: 38,
              ),
              onPressed: _togglePlay,
            ),
            // Carátula
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child:
                  widget.artworkPath != null &&
                      File(widget.artworkPath!).existsSync()
                  ? Image.file(
                      File(widget.artworkPath!),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 48,
                      height: 48,
                      color: Colors.white24,
                      child: const Icon(Icons.music_note, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
