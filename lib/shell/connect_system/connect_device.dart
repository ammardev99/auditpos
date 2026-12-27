// connect_device.dart
import 'package:flutter/material.dart';
import 'package:zi_core/zi_core_io.dart';

import '../../bar_code_scanner/bar_code_io.dart';
import 'webview_screen.dart';

class ConnectSystemDevice extends StatefulWidget {
  const ConnectSystemDevice({super.key});

  @override
  State<ConnectSystemDevice> createState() => _ConnectSystemDeviceState();
}

class _ConnectSystemDeviceState extends State<ConnectSystemDevice> {
  final TextEditingController controller = TextEditingController();

  bool get _hasConnection => controller.text.trim().isNotEmpty;

  // @override
  // void dispose() {
  //   // controller.dispose();
  //   super.dispose();
  // }

  String buildPosUrl(String input) {
    var url = input.trim();

    if (!url.startsWith("http://") && !url.startsWith("https://")) {
      url = "http://$url";
    }

    final uri = Uri.parse(url);

    var path = uri.path;

    if (path.isEmpty || path == "/") {
      path = "/";
    }

    if (!path.endsWith("index.php")) {
      if (!path.endsWith("/")) {
        path += "/";
      }
      path += "index.php";
    }

    return uri.replace(path: path).toString();
  }

  bool isValidPosUrl(String url) {
    try {
      final uri = Uri.parse(buildPosUrl(url));

      return uri.hasScheme &&
          uri.host.isNotEmpty &&
          uri.path.contains("index.php");
    } catch (_) {
      return false;
    }
  }

  void continueToPOS() {
    if (!_hasConnection) return;

    final url = buildPosUrl(controller.text);

    ZiLogger.log("Opening POS : $url");

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WebViewSystem(url: url)),
    );
  }

  Future<void> scanQr() async {
    final result = await ZiToBarCodeScanner.scan(context);

    if (result == null || result.isEmpty) return;

    setState(() {
      controller.text = result;
    });

    if (isValidPosUrl(result)) {
      _showPosFoundDialog();
    } else {
      _showInvalidDialog();
    }
  }

  void _showPosFoundDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: buildPosUrl(controller.text),
                child: Text(getProjectName(controller.text), style: ZiTypoStyles.bodySm)),

              const SizedBox(height: 12),
              const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.green,
                size: 60,
              ),
              const SizedBox(height: 12),

              const Text(
                "POS Found",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

              // const SizedBox(height: 6),

              // Text(
              //   Uri.parse(buildPosUrl(controller.text)).host,
              //   style: TextStyle(color: Colors.grey),
              // ),
            ],
          ),
          actions: [
            ZiButtonB(
              expand: true,
              label: "Continue",
              action: () {
                Navigator.pop(context);
                continueToPOS();
              },
              style: ZiButtonStyleB(borderRadius: BorderRadius.circular(12)),
            ),
          ],
        );
      },
    );
  }

  String getProjectName(String input) {
    try {
      final uri = Uri.parse(buildPosUrl(input));

      final segments = uri.pathSegments;

      if (segments.isEmpty) return "Unknown POS";

      // Remove index.php if it exists
      if (segments.last == "index.php") {
        return segments.length > 1 ? segments[segments.length - 2] : "Root";
      }

      return segments.last;
    } catch (_) {
      return "Unknown POS";
    }
  }

  void _showInvalidDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 60),
              SizedBox(height: 12),
              Text(
                "Invalid POS",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.red,
                ),
              ),

              SizedBox(height: 12),

              Text(
                "The scanned QR Code is not a valid Billing POS server.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            ZiButtonB(
              expand: true,
              label: "Scan Again",
              action: () {
                Navigator.pop(context);

                setState(() {
                  controller.clear();
                });
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),

          /// ICON
          const Icon(Icons.settings_remote_rounded, size: 80),

          const SizedBox(height: 12),

          const Text(
            "Device Pairing",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Text(
              "Scan the Device QR Code displayed on your Billing software in control panel.",
              style: TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 25),

          OutlinedButton.icon(
            onPressed: scanQr,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text("Scan Device"),
          ),

          if (_hasConnection) ...[
            // const SizedBox(height: 20),
            // _connectionCard(),
            const SizedBox(height: 20),
            ZiButtonB(
              expand: true,
              label: "Open ${getProjectName(controller.text)} Again",
              action: continueToPOS,
            ),
          ],
        ],
      ),
    );
  }
}
