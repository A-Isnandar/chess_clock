import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'settings_screen.dart';

/// Represents the possible states of the chess clock.
enum ClockState { idle, player1Active, player2Active, paused, finished }

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> with TickerProviderStateMixin {
  // Default time: 5 minutes
  int _defaultSeconds = 5 * 60;

  // Remaining time for each player (in seconds)
  late int _player1Seconds;
  late int _player2Seconds;

  Timer? _timer;
  ClockState _clockState = ClockState.idle;
  ClockState? _lastActiveState;

  // Audio
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Animation controllers for pulse effect
  late AnimationController _pulseController1;
  late AnimationController _pulseController2;

  @override
  void initState() {
    super.initState();
    _player1Seconds = _defaultSeconds;
    _player2Seconds = _defaultSeconds;

    _pulseController1 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseController2 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Keep the screen awake-like appearance (fullscreen immersive)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    _pulseController1.dispose();
    _pulseController2.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  // ─── Timer Logic ──────────────────────────────────────────────

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_clockState == ClockState.player1Active) {
          _player1Seconds--;
          if (_player1Seconds <= 0) {
            _player1Seconds = 0;
            _onTimeOut();
          }
        } else if (_clockState == ClockState.player2Active) {
          _player2Seconds--;
          if (_player2Seconds <= 0) {
            _player2Seconds = 0;
            _onTimeOut();
          }
        }
      });
    });
  }

  void _onTimeOut() {
    _timer?.cancel();
    _clockState = ClockState.finished;
    _pulseController1.stop();
    _pulseController2.stop();
    // Vibrate on timeout
    HapticFeedback.heavyImpact();
  }

  void _playClickSound() async {
    try {
      await _audioPlayer.play(AssetSource('click.mp3'));
    } catch (_) {
      // Silently handle missing audio
    }
  }

  // ─── Player Tap Handlers ──────────────────────────────────────

  void _onPlayer1Tap() {
    if (_clockState == ClockState.finished) return;
    if (_clockState == ClockState.player2Active) return; // not your turn

    _playClickSound();
    HapticFeedback.lightImpact();

    setState(() {
      _lastActiveState = ClockState.player2Active;
      _clockState = ClockState.player2Active;
      _pulseController1.stop();
      _pulseController1.reset();
      _pulseController2.repeat(reverse: true);
    });
    _startTimer();
  }

  void _onPlayer2Tap() {
    if (_clockState == ClockState.finished) return;
    if (_clockState == ClockState.player1Active) return; // not your turn

    _playClickSound();
    HapticFeedback.lightImpact();

    setState(() {
      _lastActiveState = ClockState.player1Active;
      _clockState = ClockState.player1Active;
      _pulseController2.stop();
      _pulseController2.reset();
      _pulseController1.repeat(reverse: true);
    });
    _startTimer();
  }

  // ─── Controls ─────────────────────────────────────────────────

  void _onPause() {
    if (_clockState == ClockState.idle || _clockState == ClockState.finished) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _timer?.cancel();
      _clockState = ClockState.paused;
      _pulseController1.stop();
      _pulseController2.stop();
    });
  }

  void _onReset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _timer?.cancel();
      _player1Seconds = _defaultSeconds;
      _player2Seconds = _defaultSeconds;
      _clockState = ClockState.idle;
      _pulseController1.stop();
      _pulseController1.reset();
      _pulseController2.stop();
      _pulseController2.reset();
    });
  }

  Future<void> _onSettings() async {
    // Pause if running
    if (_clockState == ClockState.player1Active || _clockState == ClockState.player2Active) {
      _onPause();
    }

    final result = await Navigator.push<int>(
      context,
      PageRouteBuilder<int>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SettingsScreen(currentSeconds: _defaultSeconds),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );

    if (result != null) {
      setState(() {
        _defaultSeconds = result;
        _player1Seconds = result;
        _player2Seconds = result;
        _clockState = ClockState.idle;
        _timer?.cancel();
        _pulseController1.stop();
        _pulseController1.reset();
        _pulseController2.stop();
        _pulseController2.reset();
      });
    }
  }

  // ─── Formatting ───────────────────────────────────────────────

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ─── Colors ───────────────────────────────────────────────────

  Color _getBackgroundColor(bool isPlayer1) {
    final isActive = isPlayer1
        ? _clockState == ClockState.player1Active
        : _clockState == ClockState.player2Active;
    final seconds = isPlayer1 ? _player1Seconds : _player2Seconds;

    if (_clockState == ClockState.finished && seconds <= 0) {
      return const Color(0xFF2D0000); // dark red for timed out player
    }
    if (_clockState == ClockState.finished) {
      return const Color(0xFF1B3A1B); // dark green tint for winner
    }
    if (isActive) {
      // Active: bright green with slight gradient feel
      return const Color(0xFF2E7D32);
    }
    if (_clockState == ClockState.idle || _clockState == ClockState.paused) {
      return const Color(0xFF0D0D0D);
    }
    // Waiting
    return const Color(0xFF1A1A1A);
  }

  Color _getTextColor(bool isPlayer1) {
    final isActive = isPlayer1
        ? _clockState == ClockState.player1Active
        : _clockState == ClockState.player2Active;
    final seconds = isPlayer1 ? _player1Seconds : _player2Seconds;

    if (_clockState == ClockState.finished && seconds <= 0) {
      return const Color(0xFFFF1744); // bright red
    }
    if (isActive) {
      return Colors.black;
    }
    return Colors.white;
  }

  // ─── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            // Player 1 (Top) — rotated 180°
            Expanded(
              child: RotatedBox(
                quarterTurns: 2,
                child: _buildPlayerArea(
                  isPlayer1: true,
                  seconds: _player1Seconds,
                  onTap: _onPlayer1Tap,
                  playerLabel: 'PLAYER 1',
                  pulseController: _pulseController1,
                ),
              ),
            ),

            // Center divider with controls
            _buildCenterControls(),

            // Player 2 (Bottom) — normal
            Expanded(
              child: _buildPlayerArea(
                isPlayer1: false,
                seconds: _player2Seconds,
                onTap: _onPlayer2Tap,
                playerLabel: 'PLAYER 2',
                pulseController: _pulseController2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerArea({
    required bool isPlayer1,
    required int seconds,
    required VoidCallback onTap,
    required String playerLabel,
    required AnimationController pulseController,
  }) {
    final bgColor = _getBackgroundColor(isPlayer1);
    final textColor = _getTextColor(isPlayer1);
    final isTimedOut = _clockState == ClockState.finished && seconds <= 0;
    final isActive = isPlayer1
        ? _clockState == ClockState.player1Active
        : _clockState == ClockState.player2Active;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        color: bgColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Player label
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor.withAlpha(isActive ? 128 : 77),
                  letterSpacing: 3,
                ),
                child: Text(playerLabel),
              ),
              const SizedBox(height: 8),

              // Time or "TIME OUT"
              if (isTimedOut)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      const Icon(
                        Icons.timer_off_rounded,
                        color: Color(0xFFFF1744),
                        size: 48,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'TIME OUT',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFF1744),
                          letterSpacing: 4,
                          shadows: [
                            Shadow(
                              color: const Color(0xFFFF1744).withAlpha(128),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                AnimatedBuilder(
                  animation: pulseController,
                  builder: (context, child) {
                    final scale = isActive
                        ? 1.0 + (pulseController.value * 0.02)
                        : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Text(
                    _formatTime(seconds),
                    style: TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      letterSpacing: 4,
                      shadows: isActive
                          ? [
                              Shadow(
                                color: Colors.black.withAlpha(51),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // Tap hint
              if (!isTimedOut && _clockState != ClockState.finished)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _canTap(isPlayer1) ? 0.6 : 0.0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 16,
                        color: textColor.withAlpha(128),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Ketuk untuk pindah giliran',
                        style: TextStyle(
                          fontSize: 12,
                          color: textColor.withAlpha(128),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canTap(bool isPlayer1) {
    if (_clockState == ClockState.finished) return false;
    if (isPlayer1) {
      return _clockState == ClockState.idle ||
          _clockState == ClockState.paused ||
          _clockState == ClockState.player1Active;
    } else {
      return _clockState == ClockState.idle ||
          _clockState == ClockState.paused ||
          _clockState == ClockState.player2Active;
    }
  }

  Widget _buildCenterControls() {
    return Container(
      color: const Color(0xFF0D0D0D),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: Icons.settings_rounded,
            label: 'Setting',
            onPressed: _onSettings,
          ),
          _buildControlButton(
            icon: _clockState == ClockState.paused
                ? Icons.play_arrow_rounded
                : Icons.pause_rounded,
            label: _clockState == ClockState.paused ? 'Resume' : 'Pause',
            onPressed: _clockState == ClockState.paused ? _onResume : _onPause,
            highlight: _clockState == ClockState.paused,
          ),
          _buildControlButton(
            icon: Icons.refresh_rounded,
            label: 'Reset',
            onPressed: _onReset,
          ),
        ],
      ),
    );
  }

  void _onResume() {
    if (_clockState != ClockState.paused) return;
    HapticFeedback.lightImpact();
    if (_lastActiveState != null) {
      setState(() {
        _clockState = _lastActiveState!;
        if (_clockState == ClockState.player1Active) {
          _pulseController1.repeat(reverse: true);
        } else if (_clockState == ClockState.player2Active) {
          _pulseController2.repeat(reverse: true);
        }
      });
      _startTimer();
    } else {
      setState(() {
        _clockState = ClockState.idle;
      });
    }
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool highlight = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: highlight
                ? const Color(0xFF4CAF50).withAlpha(51)
                : Colors.white.withAlpha(10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlight
                  ? const Color(0xFF4CAF50).withAlpha(77)
                  : Colors.white.withAlpha(18),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: highlight ? const Color(0xFF4CAF50) : Colors.white70,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: highlight ? const Color(0xFF4CAF50) : Colors.white54,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

