import 'package:flutter/material.dart';
import 'game.dart';

void main() {
  runApp(const BirdleApp());
}

class BirdleApp extends StatelessWidget {
  const BirdleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Birdle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const SchermataGioco(),
    );
  }
}

class SchermataGioco extends StatefulWidget {
  const SchermataGioco({super.key});

  @override
  State<SchermataGioco> createState() => _SchermataGiocoState();
}

class _SchermataGiocoState extends State<SchermataGioco> {
  final Game _game = Game();
  final TextEditingController _inputController = TextEditingController();
  String? _messaggioErrore;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _inviaTentativo() {
    final parola = _inputController.text.trim().toLowerCase();

    if (_game.didWin || _game.didLose) return;

    // 1. Controllo lunghezza prima di chiamare isLegalGuess (che richiede 5 caratteri)
    if (parola.length != 5) {
      setState(() {
        _messaggioErrore = 'Inserisci esattamente 5 lettere.';
      });
      return;
    }

    // 2. Controllo se la parola esiste nel dizionario di game.dart
    if (!_game.isLegalGuess(parola)) {
      setState(() {
        _messaggioErrore = 'Parola non presente nel dizionario di gioco.';
      });
      return;
    }

    // 3. Valuta il tentativo e aggiorna la griglia
    setState(() {
      _messaggioErrore = null;
      _game.guess(parola);
      _inputController.clear();
    });
  }

  void _nuovaPartita() {
    setState(() {
      _game.resetGame();
      _inputController.clear();
      _messaggioErrore = null;
    });
  }

  void _mostraParoleValide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Parole valide nel dizionario'),
        content: Text(
          'Questo motore di test accetta solo queste ${allLegalGuesses.length} parole:\n\n'
          '${allLegalGuesses.map((w) => w.toUpperCase()).join(', ')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Chiudi'),
          ),
        ],
      ),
    );
  }

  Color _coloreCasella(HitType type, ColorScheme scheme) {
    switch (type) {
      case HitType.hit:
        return Colors.green.shade600;
      case HitType.partial:
        return Colors.amber.shade700;
      case HitType.miss:
        return Colors.grey.shade600;
      case HitType.none:
        return scheme.surfaceContainerLowest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final partitaFinita = _game.didWin || _game.didLose;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BIRDLE',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Parole valide',
            onPressed: _mostraParoleValide,
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            tooltip: 'Nuova partita',
            onPressed: _nuovaPartita,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Griglia 5x5 dei tentativi
                for (final word in _game.guesses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final letter in word)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 56,
                            height: 56,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _coloreCasella(letter.type, scheme),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: letter.type == HitType.none
                                    ? scheme.outlineVariant
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              letter.char.toUpperCase(),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: letter.type == HitType.none
                                    ? scheme.onSurface
                                    : Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                // Campo di inserimento o banner risultato finale
                if (!partitaFinita) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          maxLength: 5,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Tentativo (5 lettere)',
                            hintText: 'Es. ABATE',
                            errorText: _messaggioErrore,
                            border: const OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _inviaTentativo(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 56,
                        child: FilledButton(
                          onPressed: _inviaTentativo,
                          child: const Text('Prova'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tentativi rimasti: ${_game.guessesRemaining}',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ] else ...[
                  Card(
                    color: _game.didWin
                        ? Colors.green.shade50
                        : scheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            _game.didWin
                                ? 'Complimenti, hai indovinato!'
                                : 'Tentativi esauriti!',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'La parola nascosta era: ${_game.hiddenWord.toString().toUpperCase()}',
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _nuovaPartita,
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Gioca ancora'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}