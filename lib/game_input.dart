import 'package:flutter/material.dart';

class GameInput extends StatelessWidget {
  GameInput({super.key, required this.onSubmitGuess});

  final void Function(String) onSubmitGuess;
  final _textEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _textEditingController,
              onSubmitted: (value) {
                onSubmitGuess(value);
                _textEditingController.clear();
              },
              maxLength: 5,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}