// webview_screen.dart
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:zi_core/zi_core_io.dart';

import '../../bar_code_scanner/bar_code_io.dart';

class WebViewSystem extends StatefulWidget {
  final String url;

  const WebViewSystem({super.key, required this.url});

  @override
  State<WebViewSystem> createState() => _WebViewSystemState();
}

class _WebViewSystemState extends State<WebViewSystem> {
  late final WebViewController webController;
  bool _showToolbar = false;
  double zoom = 1.0;

  static const _desktopZoom = 0.4;
  static const _tabletZoom = 0.6;
  static const _phoneZoom = 1.0;

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = "Unable to connect to Billing POS.";

  @override
  void initState() {
    super.initState();

    webController =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setUserAgent(
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/138.0 Safari/537.36",
          )
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (_) {
                setState(() {
                  _isLoading = true;
                  _hasError = false;
                });
              },

              onPageFinished: (_) async {
                setState(() {
                  _isLoading = false;
                });

                await _applyZoom();
              },

              onWebResourceError: (error) {
                setState(() {
                  _isLoading = false;
                  _hasError = true;
                  _errorMessage = error.description;
                });
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _applyZoom() async {
    await webController.runJavaScript('document.body.style.zoom="$zoom";');
  }

  Future<void> _setZoom(double value) async {
    zoom = value.clamp(0.5, 2.0);

    setState(() {});

    await _applyZoom();
  }

  Future<void> _goBack() async {
    if (await webController.canGoBack()) {
      webController.goBack();
      return;
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _scanBarcode() async {
    final result = await ZiToBarCodeScanner.scan(context);

    if (result == null || result.isEmpty) return;

    ZiLogger.log("Barcode: $result");

    await _writeToFocusedInput(result);
  }

  Future<void> _writeToFocusedInput(String value) async {
    final escaped = value.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

    await webController.runJavaScript("""
(function(){

var el=document.activeElement;

if(!el)return;

if(el.tagName==='INPUT'||el.tagName==='TEXTAREA'){

el.focus();

el.value='$escaped';

el.dispatchEvent(new Event('input',{bubbles:true}));
el.dispatchEvent(new Event('change',{bubbles:true}));

['keydown','keypress','keyup'].forEach(function(type){
el.dispatchEvent(new KeyboardEvent(type,{
key:'Enter',
code:'Enter',
keyCode:13,
which:13,
bubbles:true
}));
});

}

})();
""");
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        if (await webController.canGoBack()) {
          webController.goBack();
          return false;
        } else {
          bool? exitConfirmed = await ZiConfirmationUser.confirm(
            // ignore: use_build_context_synchronously
            context: context,
            title: "Exit",
            actionLabel: "Exit",
          );
          if (exitConfirmed == true) {
            // ignore: use_build_context_synchronously
            Navigator.pop(context);
            // Navigator.pushReplacement(
            //   context,
            //   MaterialPageRoute(builder: (_) => const ServerIpScreen()),
            // );
          }
          return false;
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              if (_isLoading)
                Positioned.fill(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text("Connecting to Billing POS..."),
                        ],
                      ),
                    ),
                  ),
                ),

              if (_hasError)
                Positioned.fill(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              color: Colors.red,
                              size: 70,
                            ),

                            const SizedBox(height: 20),

                            const Text(
                              "Connection Failed",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(_errorMessage, textAlign: TextAlign.center),

                            const SizedBox(height: 25),

                            FilledButton.icon(
                              onPressed: () {
                                setState(() {
                                  _hasError = false;
                                  _isLoading = true;
                                });

                                webController.loadRequest(
                                  Uri.parse(widget.url),
                                );
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text("Retry"),
                            ),

                            const SizedBox(height: 10),

                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Back"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              Positioned.fill(child: WebViewWidget(controller: webController)),

              Positioned(
                bottom: 60,
                left: 8,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    color: ZiColors.background,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ZiColors.border, width: 1),
                    boxShadow: const [
                      BoxShadow(blurRadius: 8, color: Colors.black12),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_showToolbar) ...[
                        _toolButton(
                          icon: Icons.desktop_windows,
                          tooltip: "Desktop",
                          onTap: () => _setZoom(_desktopZoom),
                        ),

                        _toolButton(
                          icon: Icons.tablet,
                          tooltip: "Tablet",
                          onTap: () => _setZoom(_tabletZoom),
                        ),

                        _toolButton(
                          icon: Icons.phone_android,
                          tooltip: "Phone",
                          onTap: () => _setZoom(_phoneZoom),
                        ),

                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          width: 24,
                          height: 1,
                          color: ZiColors.greyLight,
                        ),
                        _toolButton(
                          icon: Icons.zoom_in,
                          tooltip: "Zoom In",
                          onTap: () => _setZoom(zoom + .1),
                        ),

                        Text(
                          "${(zoom * 100).round()}%",
                          style: const TextStyle(fontSize: 11),
                        ),

                        _toolButton(
                          icon: Icons.zoom_out,
                          tooltip: "Zoom Out",
                          onTap: () => _setZoom(zoom - .1),
                        ),

                        // _toolButton(
                        //   icon: Icons.center_focus_strong,
                        //   tooltip: "Reset Zoom",
                        //   onTap: () => _setZoom(_phoneZoom),
                        // ),
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          width: 24,
                          height: 1,
                          color: ZiColors.greyLight,
                        ),

                        _toolButton(
                          icon: Icons.refresh,
                          tooltip: "Refresh",
                          onTap: () => webController.reload(),
                        ),

                        _toolButton(
                          icon: Icons.arrow_back,
                          tooltip: "Back",
                          onTap: _goBack,
                        ),

                        _toolButton(
                          icon: Icons.logout,
                          tooltip: "Exit",
                          onTap: () {
                            Navigator.pop(context);
                            // Navigator.pushReplacement(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (_) => const ServerIpScreen(),
                            //   ),
                            // );
                          },
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          width: 24,
                          height: 1,
                          color: ZiColors.greyLight,
                        ),
                      ],
                      Tooltip(
                        message: _showToolbar ? "Hide Tools" : "Show Tools",
                        child: IconButton(
                          icon: Icon(
                            _showToolbar ? Icons.close : Icons.settings,
                            color: ZiColors.primary,
                          ),
                          onPressed: () {
                            setState(() {
                              _showToolbar = !_showToolbar;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              //
              Positioned(
                bottom: 8,
                left: 8,
                child: ZiFABIconBtn(
                  icon: Icons.qr_code_scanner,
                  onTap: _scanBarcode,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon, color: ZiColors.textMuted),
        splashRadius: 22,
        onPressed: onTap,
      ),
    );
  }
}
