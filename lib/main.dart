import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'pages/records_list_page.dart';

void main() {
  // 在 Web 平台上禁用某些调试功能以减少错误
  if (kDebugMode) {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      // 在 Web 上不抛出未处理的错误，避免调试服务问题
      if (!kDebugMode) {
        return;
      }
    };
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Record App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const RecordsListPage(),
    );
  }
}

// Removed template counter page; app now starts at RecordsListPage.
