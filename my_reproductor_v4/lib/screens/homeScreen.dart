import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:mi_Reproductor_V4/clases/audioControllerClass.dart';
import 'package:mi_Reproductor_V4/clases/playlistClass.dart';
import 'package:mi_Reproductor_V4/screens/playlistScreen.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/clases/songClass.dart';
import 'package:mi_Reproductor_V4/screens/artistScreen.dart';
import 'package:mi_Reproductor_V4/utils/constants/colors.dart';
import 'package:mi_Reproductor_V4/utils/constants/paths.dart';
import 'package:mi_Reproductor_V4/utils/helpers/audioLoaderService.dart';
import 'package:mi_Reproductor_V4/utils/helpers/miniPlayer.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final AudioController _audioController = AudioController();
  String nombre = "Invitado";
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Song?>? _currentSongSub; 

  final OnAudioQuery audioQuery = OnAudioQuery();
  List<Playlist> playlists = [];
  List<SongModel> audios = [];
  List<Color> dominantColors = [];
  List<Song> canciones = [];

  Color? selectedBgColor;
  Color? selectedBgInvertedColor;

  late Set<String> artistasUnicos = {};

  Song? _currentSong;
  // Carpeta a filtrar
  final String folderFilter = AppPaths.musicFolder;

  @override
  void initState() {
    super.initState();
    leerDatos();
    loadAudios();
    _loadPlaylists();

    // ESCUCHAR CAMBIOS DE CANCIÓN desde AudioController
    _playerStateSub = _audioController.player.playerStateStream.listen((state) {
      // Cuando cambia la canción, actualizar _currentSong
      final newSong = _audioController.currentSong;
      if (newSong != null && newSong != _currentSong) {
        setState(() {
          _currentSong = newSong;
        });
        _setDominantColorForSong(newSong);
      }
    });

    // ESCUCHAR CAMBIOS DE CANCIÓN desde AudioController
    _currentSongSub = _audioController.currentSongStream.listen((newSong) {
      if (newSong != null && mounted) {
        setState(() {
          _currentSong = newSong;
        });
        _setDominantColorForSong(newSong);
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _currentSongSub?.cancel();
    super.dispose();
  }

  Future<void> _loadPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('playlists');
    if (raw != null && raw.isNotEmpty) {
      try {
        final List<dynamic> data = jsonDecode(raw);
        setState(() {
          playlists = data
              .map((e) => Playlist.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        });
        return;
      } catch (e) {
        debugPrint('Error parsing playlists: $e');
      }
    }
    // default empty list (no sample data)
    setState(() => playlists = []);
  }

  Future<void> _savePlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(playlists.map((p) => p.toJson()).toList());
    await prefs.setString('playlists', encoded);
  }

  Future<void> _createPlaylistDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String?>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nueva playlist'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Crear'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      final newPl = Playlist(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nombre: name,
        canciones: [],
      );
      setState(() => playlists.add(newPl));
      await _savePlaylists();
    }
  }

  void _openPlaylist(Playlist pl) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PlaylistDetailScreen(
        playlist: pl,
        allSongs: canciones,
        onChanged: (updated) async {
          final idx = playlists.indexWhere((p) => p.id == updated.id);
          if (idx >= 0) {
            setState(() => playlists[idx] = updated);
          } else {
            setState(() => playlists.add(updated));
          }
          await _savePlaylists();
        },
        onSongSelected: (song) { // <-- AÑADE ESTE CALLBACK
          setState(() {
            _currentSong = song;
          });
          _setDominantColorForSong(song);
        },
      ),
    ),
  );
}

  void loadAudios() async {
    List<SongModel> songs = await audioQuery.querySongs();

    // Filtra por carpeta
    songs = songs.where((s) => s.data.startsWith(folderFilter)).toList();

    // Convertir todos los SongModel → Song
    List<Song> listaConvertida = songs.map(convertirSong).toList();

    // Obtener artistas únicos
    artistasUnicos = AudioLoaderService.getUniqueArtists(listaConvertida);

    // Guardar en tu estado
    setState(() {
      audios = songs; // si aún quieres SongModel
      canciones = listaConvertida; // Lista de Song personalizada
    });
  }

  Future<void> leerDatos() async {
    final prefs = await SharedPreferences.getInstance();
    String nombreGuardado = prefs.getString('nombre_usuario') ?? 'Invitado';
    setState(() {
      nombre = nombreGuardado;
    });
  }

  Song convertirSong(SongModel modelo) {
    return Song(
      id: modelo.id,
      nombre: modelo.title,
      path: modelo.data,
      artista: modelo.artist ?? "",
      album: modelo.album ?? "",
    );
  }

  Future<void> _setDominantColorForSong(Song s) async {
    final color = await _extractDominantColor(s);
    setState(() {
      selectedBgColor = color ?? Color.fromARGB(255, 136, 0, 0); // fallback
      // color contrastado para texto/elementos -> blanco o negro según luminancia
      final luminance = selectedBgColor!.computeLuminance();
      selectedBgInvertedColor = (luminance > 0.5) ? Colors.black : Colors.white;
    });
  }

  Future<Color?> _extractDominantColor(Song s) async {
    try {
      // 1) si tienes artworkPath local
      if (s.artworkPath != null && File(s.artworkPath!).existsSync()) {
        final provider = FileImage(File(s.artworkPath!));
        final palette = await PaletteGenerator.fromImageProvider(
          provider,
          maximumColorCount: 20,
        );
        return palette.dominantColor?.color;
      }

      // 2) intentar obtener artwork via OnAudioQuery (bytes)
      final Uint8List? artBytes = await audioQuery.queryArtwork(
        s.id,
        ArtworkType.AUDIO,
      );
      if (artBytes != null && artBytes.isNotEmpty) {
        final provider = MemoryImage(artBytes);
        final palette = await PaletteGenerator.fromImageProvider(
          provider,
          maximumColorCount: 20,
        );
        return palette.dominantColor?.color;
      }
    } catch (e) {
      // ignora errores y devuelve null (fallback más abajo)
      debugPrint('Error extrayendo color: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BColors.darkGradient(
              selectedBgColor ?? Color.fromARGB(255, 136, 0, 0),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40, left: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hola $nombre",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            "Bienvenido de vuelta",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          child: TextField(
                            // controller: myController,
                            style: const TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Buscar en la Biblioteca',
                              hintStyle: const TextStyle(color: Colors.grey),
                              suffixIcon: IconButton(
                                icon: const Icon(
                                  Icons.search,
                                  color: Colors.grey,
                                ),
                                onPressed: () {},
                                //onPressed: _continuar,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          child: Text(
                            "Artistas disponibles",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                SizedBox(width: 20),

                                ...artistasUnicos.map((artista) {
                                  final imgPath = getArtistImagePath(artista);

                                  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArtistScreen(
            artista: artista,
            canciones: canciones,
            onSongSelected: (song) { // <-- AÑADE CALLBACK
              setState(() {
                _currentSong = song;
              });
              _setDominantColorForSong(song);
            },
          ),
        ),
      );
    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 20),
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 30,
                                            backgroundColor:
                                                Colors.grey.shade300,
                                            backgroundImage: imgPath != null
                                                ? FileImage(File(imgPath))
                                                : null,
                                          ),
                                          SizedBox(height: 5),
                                          SizedBox(
                                            width: 80,
                                            child: Text(
                                              artista,
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),

                                SizedBox(height: 60),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const SizedBox(width: 20),
                          // botón Crear
                          GestureDetector(
                            onTap: _createPlaylistDialog,
                            child: Column(
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: Colors.black12,
                                  ),
                                  child: const Icon(Icons.add, size: 36),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "Crear",
                                  style: TextStyle(color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          // playlists existentes
                          ...playlists.map((pl) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: GestureDetector(
                                onTap: () => _openPlaylist(pl),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        color: Colors.grey,
                                      ),
                                      child: const Icon(
                                        Icons.queue_music,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        pl.nombre,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                          const SizedBox(width: 20),
                        ],
                      ),
                    ),
                  ),

                  Container(
                    padding: EdgeInsets.all(20),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tus canciones",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        // ...existing code...
                        for (var c in canciones)
                          GestureDetector(
                            onTap: () async {
                              setState(() {
                                _currentSong = canciones[canciones.indexOf(c)];
                              });
                              _setDominantColorForSong(
                                canciones[canciones.indexOf(c)],
                              );
                              await _audioController.setPlaylist(
                                canciones,
                                initialIndex: canciones.indexOf(c),
                                autoPlay: true,
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: QueryArtworkWidget(
                                      id: c.id,
                                      type: ArtworkType.AUDIO,
                                      artworkWidth: 56,
                                      artworkHeight: 56,
                                      nullArtworkWidget: Container(
                                        width: 56,
                                        height: 56,
                                        color: Colors.white24,
                                        child: const Icon(
                                          Icons.music_note,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c.nombre,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (c.artista.isNotEmpty)
                                          Text(
                                            c.artista,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.more_vert,
                                    color: Colors.white70,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SizedBox(height: 100),
                        // ...existing code...
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Card(
              margin: EdgeInsets.all(0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: MiniPlayer(
                songName: _currentSong?.nombre,
                artist: _currentSong?.artista,
                filePath: _currentSong?.path,
                artworkPath: _currentSong?.artworkPath,
                bgColor: selectedBgColor,
                song: _currentSong,
                playlist: canciones,
                playlistIndex: _currentSong != null
                    ? canciones.indexOf(_currentSong!)
                    : 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String? getArtistImagePath(String artistName) {
  final formatted = artistName.toLowerCase().replaceAll(" ", "");
  final path = "/storage/emulated/0/Music/img/$formatted.png";

  if (File(path).existsSync()) {
    return path;
  }
  return null; // No existe imagen
}

Widget artistAvatar(String artist) {
  final imagePath = getArtistImagePath(artist);

  return SizedBox(
    width: 100,
    height: 100,
    child: Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: imagePath != null
              ? FileImage(File(imagePath))
              : null,
        ),
        const SizedBox(height: 5),
        Text(artist, textAlign: TextAlign.center),
      ],
    ),
  );
}
