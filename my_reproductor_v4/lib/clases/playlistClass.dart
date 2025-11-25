import 'package:mi_Reproductor_V4/clases/songClass.dart';

// ...existing code...
class Playlist {
  final String id;
  final String nombre;
  final List<Song> canciones;
  final DateTime fechaCreacion;

  Playlist({
    required this.id,
    required this.nombre,
    required this.canciones,
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  void addSong(Song song) {
    if (!canciones.any((s) => s.path == song.path)) {
      canciones.add(song);
    }
  }

  void removeSong(Song song) {
    canciones.removeWhere((s) => s.path == song.path);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'fechaCreacion': fechaCreacion.toIso8601String(),
        'canciones': canciones.map((s) => s.toJson()).toList(),
      };

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        id: j['id'] ?? '',
        nombre: j['nombre'] ?? '',
        fechaCreacion: j['fechaCreacion'] != null
            ? DateTime.parse(j['fechaCreacion'])
            : null,
        canciones: (j['canciones'] as List<dynamic>? ?? [])
            .map((e) => Song.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}
// ...existing code...