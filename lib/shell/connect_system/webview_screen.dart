import 'package:auditpos/shell/network/server_ip_screen.dart';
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

  double zoom = 1.0;

  static const _desktopZoom = 0.4;
  static const _tabletZoom = 0.6;
  static const _phoneZoom = 1.0;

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

  Future<void> _onMenuSelected(String value) async {
    switch (value) {
      case "desktop":
        await _setZoom(_desktopZoom);
        break;

      case "tablet":
        await _setZoom(_tabletZoom);
        break;

      case "phone":
        await _setZoom(_phoneZoom);
        break;

      case "zoom_in":
        await _setZoom(zoom + 0.1);
        break;

      case "zoom_out":
        await _setZoom(zoom - 0.1);
        break;

      case "zoom_reset":
        await _setZoom(_phoneZoom);
        break;

      case "refresh":
        webController.reload();
        break;

      case "back":
        await _goBack();
        break;

      case "exit":
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ServerIpScreen()),
        );
        break;
    }
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String title) {
    return PopupMenuItem(
      value: value,
      child: ListTile(leading: Icon(icon), title: Text(title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: WebViewWidget(controller: webController)),

            Positioned(
              bottom: 50,
              left: 6,
              child: PopupMenuButton<String>(
                icon: CircleAvatar(
                  child: Icon(Icons.settings_rounded, color: ZiColors.primary),
                ),
                onSelected: _onMenuSelected,
                itemBuilder:
                    (_) => [
                      _menuItem("desktop", Icons.desktop_windows, "Desktop"),
                      _menuItem("tablet", Icons.tablet, "Tablet"),
                      _menuItem("phone", Icons.phone_android, "Phone"),

                      const PopupMenuDivider(),

                      PopupMenuItem(
                        value: "zoom_in",
                        child: ListTile(
                          leading: const Icon(Icons.zoom_in),
                          title: const Text("Zoom In"),
                          trailing: Text("${(zoom * 100).round()}%"),
                        ),
                      ),

                      _menuItem("zoom_out", Icons.zoom_out, "Zoom Out"),

                      _menuItem(
                        "zoom_reset",
                        Icons.center_focus_strong,
                        "Reset Zoom",
                      ),

                      const PopupMenuDivider(),

                      _menuItem("back", Icons.arrow_back, "Back"),

                      _menuItem("refresh", Icons.refresh, "Refresh"),

                      const PopupMenuDivider(),

                      _menuItem("exit", Icons.logout, "Back to App"),
                    ],
              ),
            ),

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
    );
  }
}
