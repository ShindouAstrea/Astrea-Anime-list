import 'package:flutter/material.dart';

import 'features/news/presentation/news_screen.dart';

void main() {
  runApp(const AstreaApp());
}

class AstreaApp extends StatelessWidget {
  const AstreaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Astrea AnimeList',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
      home: const NewsScreen(),
    );
  }
}
