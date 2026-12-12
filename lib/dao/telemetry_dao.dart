import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

/// Local anonymous installation ID helper (telemetry disabled for personal use).
class TelemetryDao {
  TelemetryDao._();

  static const String _clientIdFile = 'alex_music_client_id.txt';
  static String? _cachedClientId;

  static Future<String> loadOrCreateClientId() async {
    if (_cachedClientId != null && _cachedClientId!.isNotEmpty) {
      return _cachedClientId!;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      final f = File('${dir.path}/$_clientIdFile');
      if (await f.exists()) {
        final existing = (await f.readAsString()).trim();
        if (existing.isNotEmpty) {
          _cachedClientId = existing;
          return existing;
        }
      }
      final legacy = File('${dir.path}/apolo_client_id.txt');
      if (await legacy.exists()) {
        final existing = (await legacy.readAsString()).trim();
        if (existing.isNotEmpty) {
          await f.writeAsString(existing, flush: true);
          _cachedClientId = existing;
          return existing;
        }
      }
      final generated = _generateUuidV4();
      await f.writeAsString(generated, flush: true);
      _cachedClientId = generated;
      return generated;
    } catch (_) {
      return _generateUuidV4();
    }
  }

  static String _generateUuidV4() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}-'
        '${hex(bytes[4])}${hex(bytes[5])}-'
        '${hex(bytes[6])}${hex(bytes[7])}-'
        '${hex(bytes[8])}${hex(bytes[9])}-'
        '${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}'
        '${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
  }
}
