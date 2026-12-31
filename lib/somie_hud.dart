import 'package:flutter/services.dart';

/// Calls the shared iOS loading and toast components.
abstract final class SomieHUD {
  static const MethodChannel _channel = MethodChannel('somie/hud');

  static Future<void> showLoading([String message = 'Loading...']) async {
    await _channel.invokeMethod<void>('showLoading', {'message': message});
  }

  static Future<void> hideLoading() async {
    await _channel.invokeMethod<void>('hideLoading');
  }

  static Future<void> showToast(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) async {
    await _channel.invokeMethod<void>('showToast', {
      'message': message,
      'durationMs': duration.inMilliseconds,
    });
  }

  static Future<void> hideToast() async {
    await _channel.invokeMethod<void>('hideToast');
  }
}
