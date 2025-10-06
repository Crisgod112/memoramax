import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';

import '../viewmodels/memorama_viewmodel.dart';
import 'card_widget.dart';

class MemoramaView extends StatefulWidget {
  const MemoramaView({Key? key}) : super(key: key);

  @override
  State<MemoramaView> createState() => _MemoramaViewState();
}

class _MemoramaViewState extends State<MemoramaView> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    // 🔹 Vinculamos el callback para mostrar confetti en cualquier nivel
    Future.microtask(() {
      final vm = context.read<MemoramaViewModel>();
      vm.onLevelComplete = () {
        _confettiController.play();

        // Si llega al nivel 3 y lo gana → mostrar diálogo final
        if (vm.level == 3) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showEndDialog(context, true);
          });
        }
      };
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _showEndDialog(BuildContext context, bool won) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: Text(
          won ? "🎉 ¡Felicidades!" : "⏳ Fin del juego",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: won ? Colors.green : Colors.redAccent,
          ),
        ),
        content: Text(
          won
              ? "Completaste todos los niveles, ¡eres un crack del memorama! 😎"
              : "Se acabó el tiempo... ¡inténtalo de nuevo!",
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<MemoramaViewModel>().resetGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Reiniciar"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<MemoramaViewModel>(
        builder: (context, vm, child) {
          // ⏳ Mensaje si pierde por tiempo
          if (vm.timeUp) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showEndDialog(context, false);
            });
          }

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      // 🔹 Encabezado
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          children: [
                            const Text(
                              "Memorama 🎮",
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Nivel ${vm.level}",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 🔹 Timer con ProgressBar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          children: [
                            LinearProgressIndicator(
                              value: vm.timeLeft / 30,
                              backgroundColor: Colors.white24,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                vm.timeLeft > 10
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                              ),
                              minHeight: 12,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "${vm.timeLeft}s restantes",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 🔹 Grid de tarjetas
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.all(20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                          ),
                          itemCount: vm.cards.length,
                          itemBuilder: (context, index) {
                            return CardWidget(
                              card: vm.cards[index],
                              onTap: () => vm.flipCard(vm.cards[index]),
                            );
                          },
                        ),
                      ),

                      // 🔹 Botones
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (vm.gameWon)
                              ElevatedButton.icon(
                                onPressed: () {
                                  _confettiController.stop();
                                  vm.nextLevel();
                                },
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(vm.level < 3
                                    ? "Siguiente Nivel"
                                    : "Jugar de nuevo"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.greenAccent,
                                  foregroundColor: Colors.black87,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 6,
                                ),
                              ),
                            if (vm.gameWon) const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () {
                                _confettiController.stop();
                                vm.resetGame();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text("Reiniciar"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.blueAccent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // 🔹 Confetti
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      numberOfParticles: 30,
                      colors: const [
                        Colors.red,
                        Colors.blue,
                        Colors.green,
                        Colors.orange,
                        Colors.purple,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
