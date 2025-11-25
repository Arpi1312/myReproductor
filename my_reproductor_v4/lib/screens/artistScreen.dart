import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';

class ArtistScreen extends StatelessWidget {
  final String artista;
  final List<Song> canciones;

  const ArtistScreen({
    super.key,
    required this.artista,
    required this.canciones,
  });

  String? getArtistImage(String artista) {
    final normalized = artista.toLowerCase().replaceAll(" ", "");
    final path = "/storage/emulated/0/Music/img/$normalized.png";
    final file = File(path);
    return file.existsSync() ? path : null;
  }

  @override
  Widget build(BuildContext context) {
    final img = getArtistImage(artista);

    String normalize(String s) =>
        s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

    // Debug: imprime artista recibido y artistas de las canciones
    print('Artista recibido: "${normalize(artista)}"');
    for (var c in canciones) {
      print('Canción: ${c.nombre}, artista: "${normalize(c.artista)}"');
    }

    final songsDelArtista = canciones.where((c) {
  final artistasCancion = c.artista
      .split(',')
      .map((a) => normalize(a))
      .toList();
  return artistasCancion.contains(normalize(artista));
}).toList();

    return Scaffold(
      backgroundColor: const Color(0xff0e0e0e),

      body: SafeArea(
        child: Column(
          children: [
            /// ------------------------
            ///  IMAGEN + NOMBRE
            /// ------------------------
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey.shade800,
                    backgroundImage: img != null ? FileImage(File(img)) : null,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    artista,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white24),

            /// ------------------------
            /// LISTA DE CANCIONES
            /// ------------------------
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: songsDelArtista.length,
                itemBuilder: (_, i) {
                  final s = songsDelArtista[i];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Row(
                      children: [
                        /// Número
                        Text(
                          "${i + 1}",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 18,
                          ),
                        ),

                        const SizedBox(width: 20),

                        /// Nombre de la canción
                        Expanded(
                          child: Text(
                            s.nombre,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        const Icon(Icons.more_vert, color: Colors.white54),
                      ],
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
