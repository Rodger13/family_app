import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class GrabacionAudio {
  final Uint8List bytes;
  final String extension;

  const GrabacionAudio({
    required this.bytes,
    required this.extension,
  });
}

class AudioService {
  AudioService._() {
    _player.onPlayerComplete.listen((_) {
      _reproduciendoMiembroId.value = null;
    });
  }

  static final AudioService instance = AudioService._();

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  final ValueNotifier<String?> _reproduciendoMiembroId =
      ValueNotifier<String?>(null);

  ValueListenable<String?> get cambiosReproduciendoId =>
      _reproduciendoMiembroId;

  Future<bool> iniciarGrabacion() async {
    await detenerReproduccion();

    final tienePermiso = await _recorder.hasPermission();
    if (!tienePermiso) return false;

    String ruta = '';
    if (!kIsWeb) {
      final dir = await getTemporaryDirectory();
      ruta = '${dir.path}/nota_voz_${DateTime.now().millisecondsSinceEpoch}.m4a';
    }

    final config = kIsWeb
        ? const RecordConfig(
            encoder: AudioEncoder.opus,
            bitRate: 64000,
          )
        : const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 64000,
            sampleRate: 44100,
          );

    await _recorder.start(config, path: ruta);
    return true;
  }

  Future<GrabacionAudio?> detenerGrabacion() async {
    final path = await _recorder.stop();
    if (path == null || path.isEmpty) return null;

    final bytes = await XFile(path).readAsBytes();
    if (bytes.isEmpty) return null;

    return GrabacionAudio(
      bytes: bytes,
      extension: kIsWeb ? 'webm' : 'm4a',
    );
  }

  Future<void> cancelarGrabacion() async {
    if (await _recorder.isRecording()) {
      await _recorder.cancel();
    }
  }

  Future<void> alternarReproduccion({
    required String miembroId,
    required String audioUrl,
  }) async {
    if (_reproduciendoMiembroId.value == miembroId) {
      await detenerReproduccion();
      return;
    }

    await _player.stop();
    _reproduciendoMiembroId.value = miembroId;

    try {
      await _player.play(UrlSource(audioUrl));
    } catch (e) {
      _reproduciendoMiembroId.value = null;
      debugPrint('Error reproduciendo audio: $e');
      rethrow;
    }
  }

  Future<void> detenerReproduccion() async {
    _reproduciendoMiembroId.value = null;
    await _player.stop();
  }
}