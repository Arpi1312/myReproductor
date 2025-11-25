import 'dart:io';
import 'dart:typed_data';
import 'package:mi_Reproductor_V4/clases/songClass.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';

class AudioLoaderService {
  static final OnAudioQuery _audioQuery = OnAudioQuery();

  /// Método principal para obtener todas las canciones + artwork cacheado
  static Future<List<Song>> loadSongs({String? folderFilter}) async {
    List<SongModel> songs = await _audioQuery.querySongs();

    // Filtrar por carpeta si se especificó
    if (folderFilter != null) {
      songs = songs.where((s) => s.data.startsWith(folderFilter)).toList();
    }

    List<Song> result = [];

    for (var s in songs) {
      String? artworkPath = await _getOrSaveArtwork(s.id);

      result.add(
        Song(
          id: s.id,
          nombre: s.title,
          path: s.data,
          artista: s.artist ?? "",
          album: s.album ?? "",
          artworkPath: artworkPath,
        ),
      );
    }

    return result;
  }

  /// Busca carátula cacheada; si no existe la guarda
  static Future<String?> _getOrSaveArtwork(int songId) async {
    final appDir = await getApplicationDocumentsDirectory();
    final file = File("${appDir.path}/art_$songId.png");

    // Si ya existe, usarla
    if (await file.exists()) {
      return file.path;
    }

    // Sino, obtener la carátula
    Uint8List? image = await _audioQuery.queryArtwork(
      songId,
      ArtworkType.AUDIO,
      format: ArtworkFormat.PNG,
    );

    if (image == null) return null;

    // Guardar
    await file.writeAsBytes(image);
    return file.path;
  }

  static Set<String> getUniqueArtists(List<Song> songs) {
    final Set<String> artists = {};

    for (var song in songs) {
      String raw = song.artista.trim();

      if (raw.isEmpty) continue;

      // Separar por ; , & feat. ft.
      raw
          .split(RegExp(r'[;,&]|feat\.|ft\.'))
          .map((a) => a.trim())
          .where((a) => a.isNotEmpty)
          .forEach(artists.add);
    }
    final ordered = artists.toList()..sort();
    return ordered.toSet();
  }
}
