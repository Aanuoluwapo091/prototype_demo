import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(MaterialApp(home: AnimatedMemoryGame()));
}

class AnimatedMemoryGame extends StatefulWidget {
  @override
  _AnimatedMemoryGameState createState() => _AnimatedMemoryGameState();
}

class _AnimatedMemoryGameState extends State<AnimatedMemoryGame> with TickerProviderStateMixin {
  final int gridSize = 8;
  late List<IconData> iconSet;
  late List<bool> matched;
  late List<bool> flipped;
  int? firstSelected;
  bool canTap = true;

  late List<AnimationController> controllers;
  late List<Animation<double>> animations;

  @override
  void initState() {
    super.initState();
    controllers = List.generate(
      gridSize,
      (_) => AnimationController(duration: Duration(milliseconds: 500), vsync: this),
    );
    animations = controllers.map((c) => Tween<double>(begin: 0.0, end: 1.0).animate(c)).toList();
    startNewGame();
  }

  void startNewGame() {
    List<IconData> icons = [
      Icons.star,
      Icons.cake,
      Icons.face,
      Icons.pets,
      Icons.star,
      Icons.cake,
      Icons.face,
      Icons.pets,
    ];
    icons.shuffle(Random());

    setState(() {
      iconSet = icons;
      matched = List.filled(gridSize, false);
      flipped = List.filled(gridSize, false);
      firstSelected = null;
      canTap = true;
    });

    for (var controller in controllers) {
      controller.reset();
    }
  }

  void flipCard(int index) {
    if (!canTap || flipped[index] || matched[index]) return;

    setState(() {
      flipped[index] = true;
    });
    controllers[index].forward();

    if (firstSelected == null) {
      firstSelected = index;
    } else {
      canTap = false;
      int secondSelected = index;

      Future.delayed(Duration(milliseconds: 800), () {
        bool isMatch = iconSet[firstSelected!] == iconSet[secondSelected];

        setState(() {
          if (isMatch) {
            matched[firstSelected!] = true;
            matched[secondSelected] = true;
          } else {
            flipped[firstSelected!] = false;
            flipped[secondSelected] = false;
            controllers[firstSelected!].reverse();
            controllers[secondSelected].reverse();
          }

          firstSelected = null;
          canTap = true;

          // ✅ Check for win condition
          if (matched.every((m) => m)) {
            Future.delayed(Duration(milliseconds: 300), () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text("You Win! 🎉"),
                  content: Text("Nice memory! You matched all the tiles."),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        startNewGame();
                      },
                      child: Text("Play Again"),
                    )
                  ],
                ),
              );
            });
          }
        });
      });
    }
  }

  Widget buildCard(int index) {
    return GestureDetector(
      onTap: () => flipCard(index),
      child: AnimatedBuilder(
        animation: animations[index],
        builder: (_, child) {
          final flipVal = animations[index].value;
          final isFront = flipVal < 0.5;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(pi * flipVal),
            child: Container(
              decoration: BoxDecoration(
                color: matched[index]
                    ? Colors.green
                    : isFront
                        ? Colors.grey[400]
                        : Colors.blueAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: isFront
                    ? SizedBox.shrink()
                    : Icon(iconSet[index], color: Colors.white, size: 32),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Memory Match with Flip"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: startNewGame,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: gridSize,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemBuilder: (_, index) => buildCard(index),
        ),
      ),
    );
  }
}
