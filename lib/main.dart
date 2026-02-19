import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp>
    with SingleTickerProviderStateMixin {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;

  final TextEditingController _nameController = TextEditingController();

  bool _gameOver = false;

  late final AnimationController _ticker;
  int _secondsPassed = 0;

  @override
  void initState() {
    super.initState();

    // 1-second loop
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _ticker.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (!mounted || _gameOver) return;

        setState(() {
          _secondsPassed++;

          // Every 5 seconds, hunger increases by 5 (pet gets hungrier)
          if (_secondsPassed % 5 == 0) {
            hungerLevel += 5;
            if (hungerLevel > 100) hungerLevel = 100;

            // Optional: hunger affects happiness gradually
            if (hungerLevel >= 80) {
              happinessLevel -= 5;
              if (happinessLevel < 0) happinessLevel = 0;
            }
          }
        });

        _checkWinLoss();

        // restart loop
        _ticker.forward(from: 0);
      }
    });

    _ticker.forward();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // Step 4: Mood helper
  String _getMoodText() {
    // Mood based mostly on hunger + happiness
    if (hungerLevel >= 90) return "Starving";
    if (hungerLevel >= 70) return "Hungry";
    if (happinessLevel >= 80 && hungerLevel <= 40) return "Very Happy";
    if (happinessLevel >= 50) return "Okay";
    return "Sad";
  }

  // Step 4: Dynamic tint helper
  Color _getPetTintColor() {
    if (hungerLevel >= 90) return Colors.blueGrey; // very sick-looking
    if (hungerLevel >= 70) return Colors.blueGrey.shade200;
    if (happinessLevel >= 80) return Colors.white; // normal/bright
    if (happinessLevel >= 50) return Colors.yellow.shade200;
    return Colors.grey.shade400;
  }

  // Existing actions (updated)
  void _playWithPet() {
    if (_gameOver) return;

    setState(() {
      happinessLevel += 10;
      if (happinessLevel > 100) happinessLevel = 100;

      // playing makes pet a bit hungrier
      hungerLevel += 5;
      if (hungerLevel > 100) hungerLevel = 100;
    });

    _checkWinLoss();
  }

  void _feedPet() {
    if (_gameOver) return;

    setState(() {
      hungerLevel -= 15;
      if (hungerLevel < 0) hungerLevel = 0;

      // feeding usually helps happiness too
      happinessLevel += 5;
      if (happinessLevel > 100) happinessLevel = 100;
    });

    _checkWinLoss();
  }

  void _updateHappiness() {
    // (kept from your code, but now protected)
    if (_gameOver) return;

    setState(() {
      if (hungerLevel < 30) {
        happinessLevel -= 20;
      } else {
        happinessLevel += 10;
      }
      if (happinessLevel > 100) happinessLevel = 100;
      if (happinessLevel < 0) happinessLevel = 0;
    });
  }

  void _updateHunger() {
    // (kept from your code, but now protected)
    if (_gameOver) return;

    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
        if (happinessLevel < 0) happinessLevel = 0;
      }
    });

    _checkWinLoss();
  }

 
  // Step 4: Win/Loss Logic
  void _checkWinLoss() {
    if (_gameOver) return;

    // Example rules:
    // Lose: hunger hits 100 (too hungry) OR happiness hits 0
    // Win: happiness hits 100 AND hunger <= 30 (thriving)
    if (hungerLevel >= 100) {
      _gameOver = true;
      _showEndDialog("You Lose", "$petName got too hungry!");
      return;
    }

    if (happinessLevel <= 0) {
      _gameOver = true;
      _showEndDialog("You Lose", "$petName is too sad!");
      return;
    }

    if (happinessLevel >= 100 && hungerLevel <= 30) {
      _gameOver = true;
      _showEndDialog("You Win", "$petName is thriving!");
      return;
    }
  }

  void _showEndDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            child: const Text("Restart"),
          )
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      _nameController.clear();
      happinessLevel = 50;
      hungerLevel = 50;
      _gameOver = false;
      _secondsPassed = 0;
    });

    // restart ticker after game over
    _ticker.forward(from: 0);
  }

  // UI helper: pet image with ColorFiltered
  Widget _buildPetImage() {
    return ColorFiltered(
      colorFilter: ColorFilter.mode(_getPetTintColor(), BlendMode.modulate),
      child: Image.asset(
        'assets/pet_image.png',
        height: 200,
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Pet'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
      
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Enter pet name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _gameOver
                      ? null
                      : () {
                          final name = _nameController.text.trim();
                          if (name.isEmpty) return;
                          setState(() => petName = name);
                          FocusScope.of(context).unfocus();
                        },
                  child: const Text("Set"),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Text('Name: $petName', style: const TextStyle(fontSize: 22.0)),
            const SizedBox(height: 10),

        
            Text(
              _getMoodText(),
              style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 14),

          
            _buildPetImage(),

            const SizedBox(height: 18),

            Text('Happiness Level: $happinessLevel',
                style: const TextStyle(fontSize: 18.0)),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: happinessLevel / 100, minHeight: 10),

            const SizedBox(height: 16),

            Text('Hunger Level: $hungerLevel',
                style: const TextStyle(fontSize: 18.0)),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: hungerLevel / 100, minHeight: 10),

            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: _gameOver ? null : _playWithPet,
              child: const Text('Play with Your Pet'),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: _gameOver ? null : _feedPet,
              child: const Text('Feed Your Pet'),
            ),

            const SizedBox(height: 16),

            if (_gameOver)
              const Text(
                "Game Over — press Restart in the dialog",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }
}