import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:http/http.dart' as http;

const primary = 'https://httpbin.org/get';
const backup = 'https://postman-echo.com/get';

Future<void> sendToServer(String id) async {
  for (final base in [primary, backup]) {
    try {
      final res = await http.get(Uri.parse('$base?id=${Uri.encodeComponent(id)}'));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        print('Success: $id');
        return;
      }
    } catch (_) {}
  }
  print('All servers failed');
}

void handleUri(Uri uri) {
  final id = uri.queryParameters['id'];
  if (id != null && id.isNotEmpty) sendToServer(id);
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _appLinks.getInitialLink().then((uri) { if (uri != null) handleUri(uri); });
    _appLinks.uriLinkStream.listen(handleUri);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(home: Scaffold(body: Center(child: Text('App'))));
}