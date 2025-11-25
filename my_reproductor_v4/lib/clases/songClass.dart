// ...existing code...
class Song {
  final int id;
  final String nombre;
  final String path;
  final String artista;
  final String album;
  final String? artworkPath;

  Song({
    required this.id,
    required this.nombre,
    required this.path,
    this.artista = '',
    this.album = '',
    this.artworkPath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'path': path,
        'artista': artista,
        'album': album,
        'artworkPath': artworkPath,
      };

  factory Song.fromJson(Map<String, dynamic> j) => Song(
        id: j['id'] is int ? j['id'] : int.parse(j['id'].toString()),
        nombre: j['nombre'] ?? '',
        path: j['path'] ?? '',
        artista: j['artista'] ?? '',
        album: j['album'] ?? '',
        artworkPath: j['artworkPath'],
      );
}
// ...existing code...