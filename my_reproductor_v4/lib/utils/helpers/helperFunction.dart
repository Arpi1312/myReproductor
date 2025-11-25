import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:palette_generator/palette_generator.dart';

class BHelperFunctions{
  static void navigateToScreen(BuildContext context, Widget screen){
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
  

  static Future<Color> getDominantColor(SongModel song) async {
    final artwork = await OnAudioQuery().queryArtwork(
      song.id,
      ArtworkType.AUDIO,
      format: ArtworkFormat.JPEG, // Asegura una imagen válida
    );

    if (artwork == null) {
      return Colors.grey.shade800; // Default si no hay portada
    }

    final image = MemoryImage(artwork);

    final PaletteGenerator paletteGenerator =
        await PaletteGenerator.fromImageProvider(image);

    return paletteGenerator.dominantColor?.color ?? Colors.grey.shade800;
  }

}