import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/use_cases/finance/get_finance_deposit_use_case.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/network/finance/finance_error.dart';

class PaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final String? depositUuid;

  const PaymentWebView({
    required this.paymentUrl,
    this.depositUuid,
    super.key,
  });

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  static const _pollDelays = [2, 3, 5, 8, 13, 20, 30];
  static const _pollLimit = Duration(minutes: 5);

  late final WebViewController _controller;
  Timer? _pollTimer;
  DateTime? _pollStartedAt;
  int _pollChecks = 0;
  bool _closing = false;

  FutureOr<NavigationDecision> _overrideUrlLoadingDecision(
    String urlString,
  ) async {
    final uri = Uri.tryParse(urlString);
    if (uri != null) {
      final browserSchemeList = [
        'http',
        'https',
        'file',
        'chrome',
        'data',
        'javascript',
        'about',
      ];

      if (browserSchemeList.contains(uri.scheme)) {
        return NavigationDecision.navigate;
      }

      if (await canLaunchUrl(uri)) {
        launchUrl(uri, mode: LaunchMode.externalApplication);
        return NavigationDecision.prevent;
      }
    }

    launchUrlString(urlString, mode: LaunchMode.externalApplication);
    return NavigationDecision.prevent;
  }

  bool _isPaymentReturn(Uri uri) {
    final path = uri.path.toLowerCase();
    if (path.contains('payment/return') ||
        path.contains('/payment/completed/')) {
      return true;
    }

    final deposit =
        uri.queryParameters['deposit'] ?? uri.queryParameters['deposit_uuid'];

    return deposit != null && deposit.isNotEmpty;
  }

  void _closeWith(bool finished) {
    if (_closing || !mounted) return;

    _closing = true;
    _pollTimer?.cancel();
    Navigator.of(context).pop(finished);
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'WalletClose',
        onMessageReceived: (_) => _closeWith(true),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _installCloseHook(),
          onWebResourceError: (err) {
            if (err.errorType == WebResourceErrorType.unsupportedScheme) {
              final url = err.url;
              if (url != null) _overrideUrlLoadingDecision(url);
            }
          },
          onUrlChange: (change) {
            final url = change.url;
            if (url == null) return;

            final uri = Uri.tryParse(url);
            if (uri != null && _isPaymentReturn(uri)) {
              _closeWith(true);
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.tryParse(request.url);
            if (uri != null && _isPaymentReturn(uri)) {
              _closeWith(true);

              return NavigationDecision.prevent;
            }

            return _overrideUrlLoadingDecision(request.url);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));

    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _installCloseHook() async {
    try {
      await _controller.runJavaScript(r'''
        (function() {
          if (window.__walletCloseHooked) return;
          window.__walletCloseHooked = true;

          function notify() {
            try { WalletClose.postMessage('close'); } catch (e) {}
          }

          try { window.close = notify; } catch (e) {}

          document.addEventListener('click', function(event) {
            var el = event.target;
            while (el && el !== document.body) {
              if (el.tagName === 'BUTTON' ||
                  el.tagName === 'A' ||
                  el.getAttribute('role') === 'button') {
                var text = (el.innerText || el.textContent || '')
                    .trim()
                    .toLowerCase();
                if (text === 'fermer' ||
                    text === 'close' ||
                    text === 'done' ||
                    text === 'ok' ||
                    text === 'terminer' ||
                    text === 'terminé') {
                  notify();
                }
                break;
              }
              el = el.parentElement;
            }
          }, true);
        })();
      ''');
    } catch (_) {
      // The polling fallback still closes the WebView.
    }
  }

  void _startPolling() {
    if (widget.depositUuid == null || widget.depositUuid!.isEmpty) return;

    _pollStartedAt = DateTime.now();
    _poll();
  }

  Future<void> _poll() async {
    final uuid = widget.depositUuid;
    if (uuid == null || uuid.isEmpty || !mounted || _closing) return;

    try {
      final deposit = await Modular.get<GetFinanceDepositUseCase>().call(
        GetFinanceDepositParams(uuid: uuid),
      );

      if (!mounted || _closing) return;

      if (deposit.status == 'succeeded' || deposit.status == 'failed') {
        _closeWith(true);

        return;
      }
    } on FinanceError catch (error) {
      if (!mounted || _closing) return;
      if (error.code == 'deposit_not_found' ||
          error.code.startsWith('FINANCE_')) {
        return;
      }
    } catch (_) {
      // Retried at the next interval.
    }

    if (!mounted || _closing) return;

    final left = _pollLimit - DateTime.now().difference(_pollStartedAt!);
    if (left <= Duration.zero) return;

    final seconds = _pollDelays[min(_pollChecks, _pollDelays.length - 1)];
    final wait = Duration(seconds: seconds);
    _pollChecks++;

    _pollTimer = Timer(wait < left ? wait : left, _poll);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _closeWith(false),
        ),
        title: const Text('Payment'),
      ),
      body: SafeArea(child: WebViewWidget(controller: _controller)),
    );
  }
}
