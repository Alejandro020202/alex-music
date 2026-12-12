import 'dart:io';

import 'package:flutter/foundation.dart';

/// Local-only error logger (external crash uploads disabled for personal use).
class ErrorReportDao {
  ErrorReportDao._();

  static String Function()? userName;
  static String? Function()? currentSong;
  static String currentScreen = 'Inicio';

  static bool _installed = false;

  static void install() {
    if (_installed) return;
    _installed = true;

    final previousFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      previousFlutter?.call(details);
      if (details.silent) return;
      report(details.exception, details.stack, tipo: 'error');
    };

    final previousPlatform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack, tipo: 'crash');
      return previousPlatform?.call(error, stack) ?? true;
    };
  }

  static void report(
    Object error,
    StackTrace? stack, {
    String tipo = 'error',
    bool fatal = false,
    Map<String, dynamic>? extra,
  }) {
    if (_isHarmless(error)) return;
    if (kDebugMode) {
      debugPrint('[AlexMusic][$tipo][$currentScreen] $error');
    }
  }

  static bool _isHarmless(Object error) {
    final msg = error.toString();
    if (msg.contains('No active stream to cancel')) return true;
    if (error is SocketException || msg.contains('SocketException')) {
      return msg.contains('Failed host lookup') ||
          msg.contains('Network is unreachable') ||
          msg.contains('No address associated with hostname') ||
          msg.contains('Connection reset by peer') ||
          msg.contains('Software caused connection abort');
    }
    return false;
  }
}
