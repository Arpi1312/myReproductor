import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/clases/playlistClass.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';
import 'package:mi_Reproductor_V4/screens/playerScreen.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;
  final List<Song> allSongs;
  final ValueChanged<Playlist> onChanged;
  final ValueChanged<Song>? onSongSelected;  // <-- NUEVO: callback para actualizar canción

  const PlaylistDetailScreen({
    super.key,
    required this.playlist,
    required this.allSongs,
    required this.onChanged,
    this.onSongSelected,  // <-- NUEVO
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  late Playlist pl;

  @override
  void initState() {
    super.initState();
    pl = Playlist(id: widget.playlist.id, nombre: widget.playlist.nombre, canciones: List.from(widget.playlist.canciones), fechaCreacion: widget.playlist.fechaCreacion);
  }

  Future<void> _showAddSongs() async {
    final selections = <int>{};
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Agregar canciones'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: widget.allSongs.length,
            itemBuilder: (context, i) {
              final s = widget.allSongs[i];
              final already = pl.canciones.any((x) => x.path == s.path);
              return CheckboxListTile(
                value: selections.contains(i) || already,
                onChanged: already
                    ? null
                    : (v) {
                        setState(() {
                          if (v == true)
                            selections.add(i);
                          else
                            selections.remove(i);
                        });
                      },
                title: Text(s.nombre, overflow: TextOverflow.ellipsis),
                subtitle: Text(s.artista, overflow: TextOverflow.ellipsis),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              for (final idx in selections) {
                pl.addSong(widget.allSongs[idx]);
              }
              widget.onChanged(pl);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _removeSong(Song s) {
    setState(() {
      pl.removeSong(s);
    });
    widget.onChanged(pl);
  }

  void _playPlaylist() {
    if (pl.canciones.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(song: pl.canciones[0], playlist: pl.canciones, currentIndex: 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pl.nombre),
        actions: [
          IconButton(onPressed: _showAddSongs, icon: const Icon(Icons.add)),
          IconButton(onPressed: _playPlaylist, icon: const Icon(Icons.play_arrow)),
        ],
      ),
      body: ListView.builder(
  itemCount: pl.canciones.length,
  itemBuilder: (context, i) {
    final s = pl.canciones[i];
    return ListTile(
      title: Text(s.nombre),
      subtitle: Text(s.artista),
      trailing: IconButton(
        icon: const Icon(Icons.delete),
        onPressed: () => _removeSong(s),
      ),
      onTap: () {
        // Actualiza la canción actual en homeScreen
        widget.onSongSelected?.call(s);
        Navigator.pop(context);
      },
    );
  },
),
    );
  }
}