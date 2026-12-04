import 'package:game1/game_input.dart';

import 'game.dart';
import 'tile.dart';
import 'package:flutter/material.dart';

class GamePage extends StatelessWidget {
  GamePage({super.key});

  final Game _game = Game();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 5.0,
        children: [
          for (final guess in _game.guesses)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 5.0, children: [
              for (final letter in guess)
                Tile(letter.char, letter.type)
            ]),
            GameInput(onSubmitGuess: (input) {
              print("Submitted guess: $input");
            }),
        ],
      ),
    );
  }
}
