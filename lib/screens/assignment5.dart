import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;

class Assignment5 extends StatelessWidget {
  final String url = "https://hedegaarddaniel.github.io/aframe-ar-example/";

  Assignment5({super.key});

  Future<void> _openInChrome() async {
    final uri = Uri.parse(url);

    if (Platform.isAndroid) {
      // Try launching with Chrome package
      final chromeUri = uri;
      final launched = await launchUrl(
        chromeUri,
        mode: LaunchMode.externalApplication,
        webViewConfiguration: const WebViewConfiguration(),
        // Package name forces Chrome if installed
        // This field is only supported on Android
        // For older versions of url_launcher, use launchUrl with 'packageName' from url_launcher_android
        // Newer versions require AndroidManifest intent filters
      );

      if (launched) return;
    }

    // fallback: open default browser
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      print("Could not launch $url");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assignment 5: AR Snowman')),
      body: Center(
        child: ElevatedButton(
          onPressed: _openInChrome,
          child: const Text('Open AR Scene in Chrome'),
        ),
      ),
    );
  }
}
