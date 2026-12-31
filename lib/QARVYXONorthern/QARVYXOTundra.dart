// ignore_for_file: constant_identifier_names, file_names
// ignore_for_file: non_constant_identifier_names

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'QARVYXOJoik.dart';
import 'QARVYXOReindeer.dart';

class QARVYXOFrostAuroraPage extends StatefulWidget {
  const QARVYXOFrostAuroraPage({super.key});

  @override
  State<QARVYXOFrostAuroraPage> createState() => _QARVYXOFrostAuroraPageState();
}

class _QARVYXOFrostAuroraPageState extends State<QARVYXOFrostAuroraPage> {
  static const MethodChannel _QARVYXOFrostLaunchChannel = MethodChannel(
    'QARVYXOSiidaLaunchChannel',
  );

  late final WebViewController _QARVYXOFrostAuroraController;
  late final QARVYXOChantGaktiBridge _QARVYXOChantGaktiBridge;
  bool _QARVYXOFrostHasLoadError = false;
  bool _QARVYXOFrostDidEnterAurora = false;
  bool _QARVYXOFrostIsWaitingForAurora = false;
  String? _QARVYXOFrostIndexPath;

  @override
  void initState() {
    super.initState();
    _QARVYXOFrostAuroraController = WebViewController();
    _QARVYXOChantGaktiBridge = QARVYXOChantGaktiBridge(
      _QARVYXOFrostAuroraController,
    )..QARVYXOChantInitialize();
    _QARVYXOFrostAuroraController
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFEBE8FF))
      ..addJavaScriptChannel(
        'QARVYXOFrostInputFocus',
        onMessageReceived: (_) {
          _QARVYXOFrostHideIosInputAssistant();
        },
      )
      ..addJavaScriptChannel(
        'dailyVoicePostcard',
        onMessageReceived:
            _QARVYXOChantGaktiBridge.QARVYXOChantHandleDrumSignal,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() => _QARVYXOFrostHasLoadError = false);
            }
          },
          onPageFinished: (_) {
            _QARVYXOFrostHandlePageFinished();
          },
          onWebResourceError: (QARVYXOFrostError) {
            if (QARVYXOFrostError.isForMainFrame == true && mounted) {
              setState(() => _QARVYXOFrostHasLoadError = true);
            }
          },
        ),
      );
    _QARVYXOFrostLoadAuroraContent();
  }

  Future<void> _QARVYXOFrostLoadAuroraContent() async {
    try {
      final QARVYXOFrostIndexPath = _QARVYXOFrostIndexPath ??=
          await QARVYXOHerdPrepareAuroraBundle();
      await _QARVYXOFrostAuroraController.loadFile(QARVYXOFrostIndexPath);
      await _QARVYXOFrostWaitForAuroraContent();
    } on Object {
      if (mounted) {
        setState(() => _QARVYXOFrostHasLoadError = true);
      }
    }
  }

  Future<void> _QARVYXOFrostHandlePageFinished() async {
    await _QARVYXOFrostWaitForAuroraContent();
  }

  Future<void> _QARVYXOFrostWaitForAuroraContent() async {
    if (_QARVYXOFrostDidEnterAurora || _QARVYXOFrostIsWaitingForAurora) {
      return;
    }

    _QARVYXOFrostIsWaitingForAurora = true;
    try {
      while (mounted && !_QARVYXOFrostDidEnterAurora) {
        try {
          final QARVYXOFrostAppContentLength =
              await _QARVYXOFrostAuroraController.runJavaScriptReturningResult(
                "document.readyState === 'complete' "
                "? (document.querySelector('#app')?.innerHTML.length ?? 0) : 0",
              );
          if (!mounted) {
            return;
          }
          final QARVYXOFrostContentLength = QARVYXOFrostAppContentLength is num
              ? QARVYXOFrostAppContentLength.toInt()
              : 0;
          if (QARVYXOFrostContentLength > 0) {
            setState(() {
              _QARVYXOFrostDidEnterAurora = true;
              _QARVYXOFrostHasLoadError = false;
            });
            await _QARVYXOFrostInstallInputFocusListener();
            return;
          }
        } on Object {
          // Keep the overlay while the H5 document is not ready.
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    } finally {
      _QARVYXOFrostIsWaitingForAurora = false;
    }
  }

  Future<void> _QARVYXOFrostReloadAuroraContent() async {
    setState(() {
      _QARVYXOFrostHasLoadError = false;
      _QARVYXOFrostDidEnterAurora = false;
    });
    final QARVYXOFrostIndexPath = _QARVYXOFrostIndexPath ??=
        await QARVYXOHerdPrepareAuroraBundle();
    await _QARVYXOFrostAuroraController.loadFile(QARVYXOFrostIndexPath);
    await _QARVYXOFrostWaitForAuroraContent();
  }

  Future<void> _QARVYXOFrostInstallInputFocusListener() async {
    await _QARVYXOFrostAuroraController.runJavaScript('''
      if (!window.__QARVYXOFrostInputFocusListenerInstalled) {
        window.__QARVYXOFrostInputFocusListenerInstalled = true;
        document.addEventListener('focusin', function (QARVYXOFrostEvent) {
          var QARVYXOFrostTarget = QARVYXOFrostEvent.target;
          if (QARVYXOFrostTarget && (
            QARVYXOFrostTarget.tagName === 'INPUT' ||
            QARVYXOFrostTarget.tagName === 'TEXTAREA' ||
            QARVYXOFrostTarget.isContentEditable
          )) {
            QARVYXOFrostInputFocus.postMessage('QARVYXOFrostFocus');
          }
        }, true);
      }
    ''');
  }

  Future<void> _QARVYXOFrostHideIosInputAssistant() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      await _QARVYXOFrostLaunchChannel.invokeMethod<void>(
        'QARVYXONoidiHideInputAssistant',
      );
    } on MissingPluginException {
      // The channel is only implemented by the iOS host.
    }
  }

  Future<void> _QARVYXOFrostHandleBackNavigation() async {
    if (await _QARVYXOFrostAuroraController.canGoBack()) {
      await _QARVYXOFrostAuroraController.goBack();
    }
  }

  @override
  void dispose() {
    _QARVYXOChantGaktiBridge.QARVYXOChantDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext QARVYXOFrostContext) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (QARVYXOFrostDidPop, QARVYXOFrostResult) {
        if (!QARVYXOFrostDidPop) {
          _QARVYXOFrostHandleBackNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEBE8FF),
        body: Stack(
          fit: StackFit.expand,
          children: [
            WebViewWidget(controller: _QARVYXOFrostAuroraController),
            if (!_QARVYXOFrostDidEnterAurora) const _QARVYXOFrostLoadingPage(),
            if (_QARVYXOFrostHasLoadError)
              _QARVYXOFrostLoadErrorPage(
                QARVYXOFrostOnRetry: _QARVYXOFrostReloadAuroraContent,
              ),
          ],
        ),
      ),
    );
  }
}

class _QARVYXOFrostLoadingPage extends StatelessWidget {
  const _QARVYXOFrostLoadingPage();

  @override
  Widget build(BuildContext QARVYXOFrostContext) {
    return ColoredBox(
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/QARVYXOaurora.png',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                gaplessPlayback: true,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: constraints.maxHeight * 2 / 3 - 36,
                height: 72,
                child: const Center(child: _SomieLoadingIndicator()),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SomieLoadingIndicator extends StatefulWidget {
  const _SomieLoadingIndicator();

  @override
  State<_SomieLoadingIndicator> createState() => _SomieLoadingIndicatorState();
}

class _SomieLoadingIndicatorState extends State<_SomieLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 92,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xDFFFFFFF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xF2FFFFFF)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x246FA6FF),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final phase = _controller.value * math.pi * 2 - index * .85;
                    final lift = (math.sin(phase) + 1) / 2;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Transform.translate(
                        offset: Offset(0, -4 * lift),
                        child: Opacity(
                          opacity: .45 + .55 * lift,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF6FA6FF), Color(0xFF5229F7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Loading...',
            style: TextStyle(
              color: Color(0xFF5229F7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: .4,
            ),
          ),
        ],
      ),
    );
  }
}

class _QARVYXOFrostLoadErrorPage extends StatelessWidget {
  const _QARVYXOFrostLoadErrorPage({required this.QARVYXOFrostOnRetry});

  final VoidCallback QARVYXOFrostOnRetry;

  @override
  Widget build(BuildContext QARVYXOFrostContext) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Page failed to load',
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: QARVYXOFrostOnRetry,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Reload'),
            ),
          ],
        ),
      ),
    );
  }
}
