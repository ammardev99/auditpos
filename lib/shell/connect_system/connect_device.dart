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

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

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
              const Icon(Icons.check_circle, color: Colors.green, size: 60),

              const SizedBox(height: 12),

              const Text(
                "POS Found",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.green,
                ),
              ),

              const SizedBox(height: 20),

              Text(buildPosUrl(controller.text), textAlign: TextAlign.center),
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

  Widget _connectionCard() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.dns, size: 34, color: Colors.green),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                buildPosUrl(controller.text),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Connect Billing POS")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Scan the QR Code displayed on your Billing POS server.",
              ),

              const SizedBox(height: 25),

              OutlinedButton.icon(
                onPressed: scanQr,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text("Scan Device"),
              ),

              if (_hasConnection) ...[
                const SizedBox(height: 20),
                _connectionCard(),
                const SizedBox(height: 20),
                ZiButtonB(
                  expand: true,
                  label: "Connect",
                  action: continueToPOS,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:zi_core/zi_core_io.dart';

// import '../../bar_code_scanner/bar_code_io.dart';
// import 'webview_screen.dart';

// class ConnectSystemDevcie extends StatefulWidget {
//   const ConnectSystemDevcie({super.key});

//   @override
//   State<ConnectSystemDevcie> createState() => _ConnectSystemDevcieState();
// }

// class _ConnectSystemDevcieState extends State<ConnectSystemDevcie> {
//   final TextEditingController controller = TextEditingController(
//     text: "connect again",
//   );

//   String buildPosUrl(String input) {
//     var url = input.trim();

//     if (!url.startsWith("http://") && !url.startsWith("https://")) {
//       url = "http://$url";
//     }

//     final uri = Uri.parse(url);

//     var path = uri.path;

//     if (path.isEmpty || path == "/") {
//       path = "/";
//     }

//     if (!path.endsWith("index.php")) {
//       if (!path.endsWith("/")) {
//         path += "/";
//       }
//       path += "index.php";
//     }

//     return uri.replace(path: path).toString();
//   }

//   void continueToPOS() {
//     if (controller.text.trim().isEmpty) {
//       // ZiToast.error("Please enter server URL.");
//       return;
//     }

//     final url = buildPosUrl(controller.text);

//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => WebViewSystem(url: url)),
//     );
//   }

//   Future<void> scanQr() async {
//     final result = await ZiToBarCodeScanner.scan(context);

//     if (result == null || result.isEmpty) return;

//     controller.text = result;

//     if (_isValidPosUrl(result)) {
//       _showPosFoundDialog();
//     } else {
//       _showInvalidDialog();
//     }
//   }

//   bool _isValidPosUrl(String url) {
//     try {
//       final uri = Uri.parse(buildPosUrl(url));

//       return uri.hasScheme &&
//           uri.host.isNotEmpty &&
//           uri.path.contains("index.php");
//     } catch (_) {
//       return false;
//     }
//   }

//   void _showPosFoundDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (_) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 "✓ POS Found",
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.green,
//                 ),
//               ),

//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Text(
//                     "Connect",
//                     style: const TextStyle(fontWeight: FontWeight.w600),
//                   ),
//                   // Expanded(child: Text(value)),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               // Text(buildPosUrl(controller.text), textAlign: TextAlign.center),
//             ],
//           ),
//           actions: [
//             ZiButtonB(
//               expand: true,
//               label: "Continue",
//               action: () {
//                 Navigator.pop(context);
//                 continueToPOS();
//                 ZiLogger.log(
//                   "POS URL Open web page: ${buildPosUrl(controller.text)}",
//                 );
//               },
//               style: ZiButtonStyleB(borderRadius: BorderRadius.circular(12)),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showInvalidDialog() {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: const Center(
//             child: Text(
//               "Invalid POS",
//               style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
//             ),
//           ),
//           content: const Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.error_outline, size: 64, color: Colors.red),
//               SizedBox(height: 16),
//               Text(
//                 "The scanned QR Code is not valid.",
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//           actions: [
//             SizedBox(
//               width: double.infinity,
//               child: FilledButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   controller.clear();
//                   // scanQr();
//                 },
//                 child: const Text("Scan Again"),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,

//             children: [
//               const SizedBox(height: 20),

//               Text(
//                 "Enter the server URL of your POS system.",
//                 style: Theme.of(context).textTheme.bodyMedium,
//               ),
//               Text(" ${controller.text}"),

//               // ZiInput(
//               //   controller: controller,
//               //   label: "Server URL",
//               //   hint:
//               //       "192.168.1.18/billingb",
//               //   validator: (value) {
//               //     if (value == null ||
//               //         value.trim().isEmpty) {
//               //       return "Please enter server URL";
//               //     }
//               //     return null;
//               //   },
//               // ),
//               const SizedBox(height: 24),

//               OutlinedButton.icon(
//                 onPressed: scanQr, //
//                 icon: const Icon(Icons.qr_code_scanner),
//                 label: const Text(
//                   "Scan Device",
//                 ), // http://192.168.10.11/billingb/index.php
//               ),
//               ziGap(20),
//               if (controller.text.trim().isNotEmpty && controller.text.trim() != "connect again")
//                 OutlinedButton.icon(
//                   onPressed: continueToPOS, //
//                   icon: const Icon(Icons.settings_remote_rounded),
//                   label: const Text(
//                     "Try to Connect",
//                   ), // http://192.168.10.11/billingb/index.php
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
