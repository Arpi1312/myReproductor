import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mi_Reproductor_V4/clases/audioControllerClass.dart';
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
  final AudioController _audioController = AudioController();
  late AudioPlayer _player;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player = _audioController.player;
    
    // SOLO ESCUCHAR EL ESTADO - NO CARGAR NADA
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _isPlaying = state.playing);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.filePath == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        if (widget.song != null) {
          // SOLO NAVEGAR - NO TOCAR AudioController
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PlayerScreen(
                song: widget.song!,
                bgColor: widget.bgColor,
                playlist: _audioController.playlist.isNotEmpty 
                    ? _audioController.playlist 
                    : (widget.playlist ?? [widget.song!]),
                currentIndex: _audioController.currentIndex,
              ),
            ),
          );
        }
      },
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              widget.bgColor?.withOpacity(0.8) ?? Colors.grey.withOpacity(0.8),
              widget.bgColor ?? Colors.grey,
            ],
          ),
        ),
        child: Row(
          children: [
            // Artwork
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: widget.artworkPath != null
                  ? Image.file(File(widget.artworkPath!), width: 54, height: 54, fit: BoxFit.cover)
                  : Container(
                      width: 54,
                      height: 54,
                      color: Colors.white24,
                      child: const Icon(Icons.music_note, color: Colors.white70),
                    ),
            ),
            const SizedBox(width: 12),
            
            // Song info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.songName ?? 'Unknown',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.artist ?? 'Unknown Artist',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            
            // Play/Pause button
            IconButton(
              icon: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 32,
              ),
              onPressed: _audioController.togglePlay,
            ),
          ],
        ),
      ),
    );
  }
}