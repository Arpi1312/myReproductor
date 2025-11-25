import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';

class AudioController {
  static final AudioController _instance = AudioController._internal();
  factory AudioController() => _instance;
  
  AudioController._internal() {
    player = AudioPlayer();
  }

  late final AudioPlayer player;
  List<Song> _currentPlaylist = [];
  int _currentIndex = 0;

  // Stream para notificar cambios de canción
  final StreamController<Song?> _currentSongController = StreamController<Song?>.broadcast();
  Stream<Song?> get currentSongStream => _currentSongController.stream;

  Song? get currentSong => _currentPlaylist.isEmpty ? null : _currentPlaylist[_currentIndex];
  List<Song> get playlist => _currentPlaylist;
  int get currentIndex => _currentIndex;

  Future<void> setPlaylist(List<Song> songs, {int initialIndex = 0, bool autoPlay = true}) async {
    if (songs.isEmpty) return;
    
    _currentPlaylist = songs;
    _currentIndex = initialIndex.clamp(0, songs.length - 1);
    
    try {
      await player.setFilePath(songs[_currentIndex].path);
      _currentSongController.add(currentSong); // <-- NOTIFICAR CAMBIO
      if (autoPlay) await player.play();
    } catch (e) {
      print('Error loading song: $e');
    }
  }

  Future<void> next() async {
    if (_currentIndex < _currentPlaylist.length - 1) {
      _currentIndex++;
      try {
        await player.setFilePath(_currentPlaylist[_currentIndex].path);
        _currentSongController.add(currentSong); // <-- NOTIFICAR CAMBIO
        await player.play();
      } catch (e) {
        print('Error playing next: $e');
      }
    }
  }

  Future<void> previous() async {
    if (_currentIndex > 0) {
      _currentIndex--;
      try {
        await player.setFilePath(_currentPlaylist[_currentIndex].path);
        _currentSongController.add(currentSong); // <-- NOTIFICAR CAMBIO
        await player.play();
      } catch (e) {
        print('Error playing previous: $e');
      }
    }
  }

  Future<void> togglePlay() async {
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  Future<void> seek(Duration position) => player.seek(position);

  void dispose() {
    _currentSongController.close();
    player.dispose();
  }
}