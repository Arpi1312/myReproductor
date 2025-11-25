import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/clases/audioControllerClass.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';
import 'package:on_audio_query/on_audio_query.dart';

class ArtistScreen extends StatefulWidget {
  final String artista;
  final List<Song> canciones;
  final ValueChanged<Song>? onSongSelected; // <-- AÑADE callback

  const ArtistScreen({
    super.key,
    required this.artista,
    required this.canciones,
    this.onSongSelected, // <-- AÑADE
  });

  @override
  State<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends State<ArtistScreen> {
  final AudioController _audioController = AudioController();

  String? getArtistImage(String artista) {
    final normalized = artista.toLowerCase().replaceAll(" ", "");
    final path = "/storage/emulated/0/Music/img/$normalized.png";
    final file = File(path);
    return file.existsSync() ? path : null;
  }

  String normalize(String s) =>
      s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

  @override
  Widget build(BuildContext context) {
    final img = getArtistImage(widget.artista);

    // Filtrar canciones del artista
    final songsDelArtista = widget.canciones.where((c) {
      final artistasCancion = c.artista
          .split(',')
          .map((a) => normalize(a))
          .toList();
      return artistasCancion.contains(normalize(widget.artista));
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xff0e0e0e),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER con imagen y nombre
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Botón atrás
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  
                  // Avatar del artista
                  CircleAvatar(
                    radius: 80,
                    backgroundColor: Colors.grey.shade800,
                    backgroundImage: img != null ? FileImage(File(img)) : null,
                    child: img == null
                        ? const Icon(Icons.person, size: 80, color: Colors.white54)
                        : null,
                  ),
                  const SizedBox(height: 20),
                  
                  // Nombre del artista
                  Text(
                    widget.artista,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  
                  // Contador de canciones
                  Text(
                    "${songsDelArtista.length} canción${songsDelArtista.length != 1 ? 'es' : ''}",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Botón Play All
                  ElevatedButton.icon(
                    onPressed: songsDelArtista.isEmpty
                        ? null
                        : () async {
                            widget.onSongSelected?.call(songsDelArtista[0]);
                            await _audioController.setPlaylist(
                              songsDelArtista,
                              initialIndex: 0,
                              autoPlay: true,
                            );
                            Navigator.pop(context);
                          },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text("Reproducir todo"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white24),

            /// LISTA DE CANCIONES
            Expanded(
              child: songsDelArtista.isEmpty
                  ? const Center(
                      child: Text(
                        "No hay canciones de este artista",
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: songsDelArtista.length,
                      itemBuilder: (_, i) {
                        final s = songsDelArtista[i];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () async {
                              // Notificar a homeScreen
                              widget.onSongSelected?.call(s);
                              
                              // Reproducir
                              await _audioController.setPlaylist(
                                songsDelArtista,
                                initialIndex: i,
                                autoPlay: true,
                              );
                              
                              // Cerrar pantalla
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  // Número
                                  SizedBox(
                                    width: 30,
                                    child: Text(
                                      "${i + 1}",
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  // Artwork
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: QueryArtworkWidget(
                                      id: s.id,
                                      type: ArtworkType.AUDIO,
                                      artworkWidth: 50,
                                      artworkHeight: 50,
                                      nullArtworkWidget: Container(
                                        width: 50,
                                        height: 50,
                                        color: Colors.white24,
                                        child: const Icon(
                                          Icons.music_note,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  // Nombre de la canción
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.nombre,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (s.album.isNotEmpty)
                                          Text(
                                            s.album,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.white54,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),

                                  const Icon(Icons.more_vert, color: Colors.white54),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}