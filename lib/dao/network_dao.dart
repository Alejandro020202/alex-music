import 'dart:io';

import 'package:flutter/services.dart';

/// Connection state from Android ConnectivityManager / iOS NWPathMonitor (`apolo/network`).
class NetworkStatus {
  final bool connected;

  /// Mobile data (or a hotspot): the user may want lower streaming quality.
  final bool metered;

  const NetworkStatus({required this.connected, required this.metered});

  static const unknown = NetworkStatus(connected: true, metered: false);
}

class NetworkDao {
  static const MethodChannel _channel = MethodChannel('apolo/network');

  /// Never throws; when unknown it reports "online, Wi-Fi".
  static Future<NetworkStatus> status() async {
    if (!(Platform.isAndroid || Platform.isIOS)) return NetworkStatus.unknown;
    try {
      final m = await _channel
          .invokeMapMethod<String, bool>('status')
          .timeout(const Duration(seconds: 2));
      if (m == null) return NetworkStatus.unknown;
      return NetworkStatus(
        connected: m['connected'] ?? true,
        metered: m['metered'] ?? false,
      );
    } catch (_) {
      return NetworkStatus.unknown;
    }
  }
}
