import 'dart:async';
import 'package:flutter/material.dart';
import '../models/card_model.dart';

class MemoramaViewModel extends ChangeNotifier {
  List<CardModel> _cards = [];
  CardModel? _firstSelected;
  int _level = 1;
  bool _gameWon = false;

  Timer? _timer;
  int _timeLeft = 30; // tiempo inicial por nivel
  bool _timeUp = false;

  VoidCallback? onLevelComplete; // callback para confetti

  List<CardModel> get cards => _cards;
  int get level => _level;
  bool get gameWon => _gameWon;
  int get timeLeft => _timeLeft;
  bool get timeUp => _timeUp;

  MemoramaViewModel() {
    _initializeCards();
    _startTimer();
  }

  void _initializeCards() {
    _gameWon = false;
    _firstSelected = null;
    _timeUp = false;

    final baseContents = [
      "⭐", "❤️", "🍀", "🔥", "⚡", "🌙", "🌈", "🍎",
      "🍇", "🐶", "🐱", "🐵"
    ];

    final pairsCount = 2 + _level * 2; // 4, 6, 8
    final contents = baseContents.take(pairsCount).toList();

    _cards = [];
    for (var c in contents) {
      _cards.add(CardModel(id: c.hashCode, content: c));
      _cards.add(CardModel(id: c.hashCode + 1, content: c));
    }
    _cards.shuffle();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _timeLeft--;
        notifyListeners();
      } else {
        _timeUp = true;
        _gameWon = false;
        _timer?.cancel();
        _level = 1; // vuelve al nivel 1 si pierde
        notifyListeners();
      }
    });
  }

  void flipCard(CardModel card) {
    if (card.isFlipped || card.isMatched || _gameWon || _timeUp) return;

    card.isFlipped = true;
    notifyListeners();

    if (_firstSelected == null) {
      _firstSelected = card;
    } else {
      _checkMatch(_firstSelected!, card);
      _firstSelected = null;
    }
  }

  void _checkMatch(CardModel first, CardModel second) async {
    if (first.content == second.content) {
      first.isMatched = true;
      second.isMatched = true;
      notifyListeners();

      if (_cards.every((c) => c.isMatched)) {
        _gameWon = true;
        _timer?.cancel();

        // 🎁 Añadir 10 segundos extra
        _timeLeft += 10;

        // 🎉 Notificar confetti al completar CUALQUIER nivel
        if (onLevelComplete != null) {
          onLevelComplete!();
        }

        notifyListeners();
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 700));
      first.isFlipped = false;
      second.isFlipped = false;
      notifyListeners();
    }
  }

  /// Reinicia el juego manteniendo el mismo nivel
  void resetGame() {
    _initializeCards();
    _timeLeft = 30; // siempre reinicia en 30 seg
    _startTimer();
    notifyListeners();
  }

  /// Avanza al siguiente nivel manteniendo el tiempo restante
  void nextLevel() {
    if (_level < 3) {
      _level++;
    } else {
      _level = 1; // reinicia si ya estaba en el 3
      _timeLeft = 30; // reinicia tiempo al volver al nivel 1
    }
    _initializeCards();
    _startTimer();
    notifyListeners();
  }
}
