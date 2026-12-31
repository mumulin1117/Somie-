// ignore_for_file: file_names, non_constant_identifier_names

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class QARVYXOChantGaktiBridge {
  QARVYXOChantGaktiBridge(this._controller);

  static const MethodChannel _channel = MethodChannel(
    'QARVYXOFjellStoreChannel',
  );

  final WebViewController _controller;

  void QARVYXOChantInitialize() {
    _channel.setMethodCallHandler((call) async {
      await _sendToH5(call.method, call.arguments);
    });
  }

  Future<void> QARVYXOChantHandleDrumSignal(JavaScriptMessage message) async {
    final data = _parseMessage(message.message);
    final type = data?['type']?.toString();
    if (type != 'startPurchase') {
      return;
    }

    try {
      await _channel.invokeMethod<void>('startPurchase', data);
    } catch (error) {
      await _sendToH5(
        'purchaseFailed',
        <String, dynamic>{
          'request_id': data?['request_id'] ?? data?['requestId'] ?? '',
          'product_id': data?['productId'] ?? data?['product_id'] ?? '',
          'message': error is PlatformException
              ? error.message ?? error.code
              : error.toString(),
          'cancelled': false,
        },
      );
    }
  }

  Future<void> _sendToH5(String method, dynamic data) {
    return _controller.runJavaScript(
      'window.DailyVoicePostcardNative?.[${jsonEncode(method)}]'
      '?.(${jsonEncode(data)});',
    );
  }

  Map<String, dynamic>? _parseMessage(String message) {
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } on FormatException {
      // iOS WKScriptMessage 的对象消息可能以 {key: value} 字符串传入。
    }

    final raw = message.trim();
    if (!raw.startsWith('{') || !raw.endsWith('}')) {
      return null;
    }
    return <String, dynamic>{
      for (final entry in raw.substring(1, raw.length - 1).split(','))
        if (entry.indexOf(':') > 0)
          entry.substring(0, entry.indexOf(':')).trim():
              entry.substring(entry.indexOf(':') + 1).trim(),
    };
  }

  void QARVYXOChantDispose() {
    _channel.setMethodCallHandler(null);
  }
}
