import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'logic/game_state.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameState(),
      child: const TriviaRPGApp(),
    ),
  );
}

class TriviaRPGApp extends StatelessWidget {
  const TriviaRPGApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trivia RPG',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        useMaterial3: true,
      ),
      home: GameScreen(),
    );
  }
}
