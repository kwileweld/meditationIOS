import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../core/theme/app_theme.dart';

class MeditationPlayerScreen extends StatefulWidget {
  final int durationMinutes;
  final String sound;

  const MeditationPlayerScreen({
    super.key,
    this.durationMinutes = 5,
    this.sound = 'none',
  });

  @override
  State<MeditationPlayerScreen> createState() => _MeditationPlayerScreenState();
}

class _MeditationPlayerScreenState extends State<MeditationPlayerScreen>
    with SingleTickerProviderStateMixin {
  late int _secondsLeft;
  bool _isPlaying = true;
  Timer? _timer;

  late AnimationController _breathController;
  late Animation<double> _scaleAnimation;

  bool _isInhaling = true;
  String _breathText = 'Вдох';
  int _breathSecond = 4;

  final AudioPlayer _bgPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.durationMinutes * 60;

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem<double>(tween: Tween<double>(begin: 0.6, end: 1.0), weight: 1),
      TweenSequenceItem<double>(tween: Tween<double>(begin: 1.0, end: 0.6), weight: 1),
    ]).animate(_breathController);

    _breathController.addListener(_onBreathPhase);
    _breathController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _breathController.reset();
        _breathController.forward();
      }
    });

    _breathController.forward();
    _startTimer();
    _initBgSound();
  }

   Future<void> _initBgSound() async {
    if (widget.sound == 'none') return;
    try {
      await _bgPlayer.setAsset('assets/audio/${widget.sound}.mp3');
      await Future.delayed(const Duration(milliseconds: 500));
      _bgPlayer.setLoopMode(LoopMode.one);
      await _bgPlayer.play();
    } catch (e) {
      // Файлы не найдены — работаем без звука
    }
  }

  void _onBreathPhase() {
    final isInhaling = _breathController.value < 0.5;
    if (isInhaling != _isInhaling) {
      setState(() {
        _isInhaling = isInhaling;
        _breathText = _isInhaling ? 'Вдох' : 'Выдох';
      });
    }
    final newSecond = _isInhaling
        ? ((_breathController.value * 8) % 4).toInt() + 1
        : (((_breathController.value * 8) - 4) % 4).toInt() + 1;
    if (newSecond != _breathSecond) {
      setState(() => _breathSecond = newSecond);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPlaying) return;
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          timer.cancel();
          _isPlaying = false;
          _breathController.stop();
          _bgPlayer.stop();
          _showCompleteDialog();
        }
      });
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _breathController.forward();
        _bgPlayer.play();
      } else {
        _breathController.stop();
        _bgPlayer.pause();
      }
    });
  }

  void _showCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Медитация завершена'),
        content: Text('Отличная работа!\nВы медитировали ${widget.durationMinutes} мин.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.pop();
            },
            child: const Text('Завершить'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    _bgPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    final progress = widget.durationMinutes > 0
        ? _secondsLeft / (widget.durationMinutes * 60)
        : 0.0;

    return AnimatedBuilder(
      animation: _breathController,
      builder: (context, child) {
        final t = _breathController.value;
        final double colorT;
        if (t <= 0.5) {
          colorT = t / 0.5;
        } else {
          colorT = 1.0 - ((t - 0.5) / 0.5);
        }
        final curvedColorT = Curves.easeInOut.transform(colorT);
        final bgColor = Color.lerp(
          const Color(0xFF121212),
          const Color(0xFFE8E8F0),
          curvedColorT,
        )!;
        final isLight = curvedColorT > 0.5;

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        height: 240,
                        child: CircularProgressIndicator(
                          value: 1.0 - progress,
                          strokeWidth: 4,
                          backgroundColor: (isLight ? Colors.black : Colors.white).withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _isInhaling ? AppTheme.primaryColor : AppTheme.primaryColor.withOpacity(0.6),
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: _isInhaling
                                  ? [AppTheme.primaryColor, const Color(0xFF96BAFF)]
                                  : [AppTheme.primaryColor.withOpacity(0.5), const Color(0xFF96BAFF).withOpacity(0.5)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryColor.withOpacity(0.3),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.self_improvement, size: 70, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  
                  Text(_breathText, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w300, letterSpacing: 3, color: isLight ? Colors.black87 : Colors.white70)),
                  const SizedBox(height: 4),
                  Text('$_breathSecond сек', style: TextStyle(fontSize: 16, color: isLight ? Colors.black54 : Colors.white54)),
                  const SizedBox(height: 24),
                  Text('$minutes:$seconds', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w200, letterSpacing: 4, color: isLight ? Colors.black54 : Colors.white54)),
                  const SizedBox(height: 4),
                  Text('Дыхание · ${widget.durationMinutes} мин', style: TextStyle(color: isLight ? Colors.black45 : Colors.grey[400], fontSize: 14)),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: (isLight ? Colors.black : Colors.white).withOpacity(0.08),
                        shape: BoxShape.circle,
                        border: Border.all(color: (isLight ? Colors.black : Colors.white).withOpacity(0.15)),
                      ),
                      child: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 40, color: isLight ? Colors.black87 : Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () {
                      _timer?.cancel();
                      _breathController.stop();
                      _bgPlayer.stop();
                      context.pop();
                    },
                    child: Text('Завершить', style: TextStyle(color: isLight ? Colors.black45 : Colors.grey[500])),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}