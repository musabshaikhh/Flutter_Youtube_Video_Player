import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// ---------------------------------------------------------------------------
// Design tokens
// ---------------------------------------------------------------------------

abstract final class _AppColors {
  static const surface = Color(0xF8FFFFFF);
  static const primary = Color(0xFF1E1B4B);
  static const muted = Color(0xFF64748B);
  static const faint = Color(0xFF94A3B8);
  static const border = Color(0x33FFFFFF);

  static const accentStart = Color(0xFF6366F1);
  static const accentMid = Color(0xFF8B5CF6);
  static const accentEnd = Color(0xFFEC4899);

  static const bgTop = Color(0xFFEEF2FF);
  static const bgMid = Color(0xFFFDF2F8);
  static const bgBottom = Color(0xFFF5F3FF);

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentStart, accentMid, accentEnd],
  );

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgTop, bgMid, bgBottom],
    stops: [0.0, 0.55, 1.0],
  );

  static const playGradient = LinearGradient(
    begin: Alignment(-0.8, -1),
    end: Alignment(0.8, 1),
    colors: [accentStart, accentMid, accentEnd],
  );

  static const pauseGradient = LinearGradient(
    begin: Alignment(-0.8, -1),
    end: Alignment(0.8, 1),
    colors: [Color(0xFF7C3AED), Color(0xFFA855F7), Color(0xFFF472B6)],
  );
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: _AppColors.bgTop,
        colorScheme: const ColorScheme.light(
          primary: _AppColors.accentMid,
          onPrimary: Colors.white,
          surface: _AppColors.surface,
          onSurface: _AppColors.primary,
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
            color: _AppColors.primary,
          ),
          titleMedium: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.2,
            color: _AppColors.primary,
            height: 1.35,
          ),
          bodySmall: TextStyle(
            fontSize: 13,
            color: _AppColors.muted,
            letterSpacing: -0.1,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
            color: _AppColors.faint,
          ),
        ),
        sliderTheme: const SliderThemeData(
          trackHeight: 3,
          activeTrackColor: _AppColors.accentMid,
          inactiveTrackColor: Color(0x338B5CF6),
          thumbColor: _AppColors.accentStart,
          overlayColor: Color(0x268B5CF6),
        ),
        extensions: const [
          YoutubePlayerTheme(
            progressBarActiveColor: _AppColors.accentMid,
            controlsColor: Colors.white,
          ),
        ],
      ),
      home: const YouTubePlayerScreen(),
    );
  }
}

class YouTubePlayerScreen extends StatefulWidget {
  const YouTubePlayerScreen({super.key});

  @override
  State<YouTubePlayerScreen> createState() => _YouTubePlayerScreenState();
}

class _YouTubePlayerScreenState extends State<YouTubePlayerScreen> {
  static const _defaultVideoId = '7dYH9ssT88M';

  static const _quickPicks = [
    ('Lo-fi beats', 'jfKfPfyJRdk'),
    ('Nature 4K', '7dYH9ssT88M'),
    ('Flutter intro', '1gDhl4leEzA'),
  ];

  late YoutubePlayerController _controller;
  late final TextEditingController _urlController;

  StreamSubscription<YoutubePlayerValue>? _playerSub;
  StreamSubscription<YoutubeVideoState>? _videoSub;

  PlayerState _playerState = PlayerState.unknown;
  String _title = '';
  String _author = '';
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _loadedFraction = 0;
  bool _isMuted = false;
  int _volume = 100;
  double _playbackRate = 1.0;
  bool _isSeeking = false;
  double? _pendingPlaybackRate;

  bool get _isPlaying => _playerState == PlayerState.playing;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: 'https://www.youtube.com/watch?v=$_defaultVideoId',
    );
    _controller = _createController(_defaultVideoId);
    _listenToPlayer();
  }

  YoutubePlayerController _createController(String videoId) {
    return YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
    );
  }

  void _listenToPlayer() {
    _playerSub?.cancel();
    _videoSub?.cancel();

    _playerSub = _controller.stream.listen((value) {
      if (!mounted) return;
      setState(() {
        _playerState = value.playerState;
        _title = value.metaData.title;
        _author = value.metaData.author;
        if (value.metaData.duration > Duration.zero) {
          _duration = value.metaData.duration;
        }
        final rate = value.playbackRate;
        if (_pendingPlaybackRate != null) {
          if ((rate - _pendingPlaybackRate!).abs() < 0.01) {
            _pendingPlaybackRate = null;
            _playbackRate = rate;
          }
        } else if (rate > 0) {
          _playbackRate = rate;
        }
      });
    });

    _videoSub = _controller.videoStateStream.listen((state) {
      if (!mounted || _isSeeking) return;
      setState(() {
        _position = state.position;
        _loadedFraction = state.loadedFraction;
      });
    });
  }

  Future<void> _loadVideo(String input, {bool autoPlay = true}) async {
    final trimmed = input.trim();
    final videoId = YoutubePlayerController.convertUrlToId(trimmed);
    if (videoId == null) {
      _showMessage('Enter a valid YouTube URL or video ID');
      return;
    }

    _urlController.text = trimmed.contains('http')
        ? trimmed
        : 'https://www.youtube.com/watch?v=$videoId';

    setState(() {
      _title = '';
      _author = '';
      _position = Duration.zero;
      _duration = Duration.zero;
      _loadedFraction = 0;
      _playerState = PlayerState.unknown;
      _playbackRate = 1.0;
      _pendingPlaybackRate = null;
    });

    if (trimmed.contains('http')) {
      await _controller.loadVideo(trimmed);
    } else {
      await _controller.loadVideoById(videoId: videoId);
    }

    if (autoPlay) await _controller.playVideo();
  }

  Future<void> _togglePlayPause() async {
    HapticFeedback.lightImpact();
    if (_isPlaying) {
      await _controller.pauseVideo();
    } else {
      await _controller.playVideo();
    }
  }

  Future<double> _readCurrentTime() async {
    try {
      return await _controller.currentTime;
    } catch (_) {
      return _position.inMilliseconds / 1000.0;
    }
  }

  Future<void> _seekToSeconds(double seconds, {bool allowSeekAhead = true}) {
    if (kIsWeb) {
      // Web iframe bridge only supports single-arg player calls.
      return _controller.webViewController.runJavaScript(
        'player.seekTo($seconds);',
      );
    }
    return _controller.seekTo(
      seconds: seconds,
      allowSeekAhead: allowSeekAhead,
    );
  }

  Future<void> _syncPositionFromPlayer() async {
    final actual = await _readCurrentTime();
    if (!mounted) return;
    setState(() {
      _position = Duration(milliseconds: (actual * 1000).round());
    });
  }

  Future<void> _skipSeconds(int seconds) async {
    HapticFeedback.selectionClick();

    final current = await _readCurrentTime();
    final maxSeconds = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds / 1000.0
        : current + seconds.abs();
    final target = (current + seconds).clamp(0.0, maxSeconds);

    setState(() {
      _position = Duration(milliseconds: (target * 1000).round());
    });

    await _seekToSeconds(target);
    await _syncPositionFromPlayer();
  }

  Future<void> _toggleMute() async {
    if (_isMuted) {
      await _controller.unMute();
    } else {
      await _controller.mute();
    }
    final muted = await _controller.isMuted;
    if (mounted) setState(() => _isMuted = muted);
  }

  Future<void> _setVolume(int value) async {
    await _controller.setVolume(value);
    if (mounted) setState(() => _volume = value);
  }

  Future<void> _setPlaybackRate(double rate) async {
    HapticFeedback.selectionClick();
    setState(() {
      _pendingPlaybackRate = rate;
      _playbackRate = rate;
    });
    await _controller.setPlaybackRate(rate);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: const TextStyle(fontSize: 13)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _AppColors.primary,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final total = duration.inSeconds;
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    final seconds = total % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _playerSub?.cancel();
    _videoSub?.cancel();
    _urlController.dispose();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const _GradientBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          _AppColors.accentGradient.createShader(bounds),
                      child: Text(
                        'Watch',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                const SizedBox(height: 24),
                _SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: YoutubePlayer(controller: _controller),
                  ),
                ),
                const SizedBox(height: 16),
                if (_title.isNotEmpty) ...[
                  Text(
                    _title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (_author.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(_author, style: theme.textTheme.bodySmall),
                  ],
                  const SizedBox(height: 20),
                ],
                _SurfaceCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            _formatDuration(_position),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _AppColors.muted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _formatDuration(_duration),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _AppColors.muted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                          ),
                          overlayShape: SliderComponentShape.noOverlay,
                        ),
                        child: Slider(
                          value: _duration.inMilliseconds > 0
                              ? (_position.inMilliseconds /
                                      _duration.inMilliseconds)
                                  .clamp(0.0, 1.0)
                              : _loadedFraction.clamp(0.0, 1.0),
                          onChangeStart: (_) => _isSeeking = true,
                          onChanged: (value) {
                            final maxMs = _duration.inMilliseconds;
                            if (maxMs <= 0) return;
                            setState(() {
                              _position = Duration(
                                milliseconds: (value * maxMs).round(),
                              );
                            });
                          },
                          onChangeEnd: (value) async {
                            final maxMs = _duration.inMilliseconds;
                            if (maxMs <= 0) {
                              setState(() => _isSeeking = false);
                              return;
                            }
                            await _seekToSeconds(value * maxMs / 1000.0);
                            if (!mounted) return;
                            setState(() => _isSeeking = false);
                            await _syncPositionFromPlayer();
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _AppColors.accentStart.withValues(alpha: 0.08),
                              _AppColors.accentEnd.withValues(alpha: 0.06),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: _AppColors.accentMid.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _GhostIconButton(
                                icon: Icons.replay_10_rounded,
                                onPressed: () => _skipSeconds(-10),
                              ),
                              const SizedBox(width: 12),
                              _PrimaryPlayButton(
                                isPlaying: _isPlaying,
                                onPressed: _togglePlayPause,
                              ),
                              const SizedBox(width: 12),
                              _GhostIconButton(
                                icon: Icons.forward_10_rounded,
                                onPressed: () => _skipSeconds(10),
                              ),
                              const SizedBox(width: 12),
                              _GhostIconButton(
                                icon: _isMuted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                                onPressed: _toggleMute,
                              ),
                              const SizedBox(width: 12),
                              _GhostIconButton(
                                icon: Icons.fullscreen_rounded,
                                onPressed: () => _controller.enterFullScreen(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Icon(
                            Icons.tune_rounded,
                            size: 15,
                            color: _AppColors.faint,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Slider(
                              value: _volume.toDouble(),
                              min: 0,
                              max: 100,
                              onChanged: (v) => _setVolume(v.round()),
                            ),
                          ),
                          SizedBox(
                            width: 32,
                            child: Text(
                              '$_volume',
                              textAlign: TextAlign.end,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: _AppColors.muted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      _SpeedSelector(
                        selected: _playbackRate,
                        onSelected: _setPlaybackRate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SearchBar(
                  controller: _urlController,
                  onSubmit: _loadVideo,
                ),
                const SizedBox(height: 20),
                Text('QUICK PICKS', style: theme.textTheme.labelSmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickPicks.map((pick) {
                    return _OutlinePill(
                      label: pick.$1,
                      onTap: () => _loadVideo(pick.$2),
                    );
                  }).toList(),
                ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// UI components
// ---------------------------------------------------------------------------

class _GradientBackground extends StatelessWidget {
  const _GradientBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: _AppColors.backgroundGradient),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _GradientOrb(
              size: 260,
              colors: [
                Color(0x408B5CF6),
                Color(0x00EC4899),
              ],
            ),
          ),
          Positioned(
            top: 180,
            left: -100,
            child: _GradientOrb(
              size: 220,
              colors: [
                Color(0x356366F1),
                Color(0x008B5CF6),
              ],
            ),
          ),
          Positioned(
            bottom: 60,
            right: -40,
            child: _GradientOrb(
              size: 200,
              colors: [
                Color(0x30F472B6),
                Color(0x00A855F7),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientOrb extends StatelessWidget {
  const _GradientOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: colors),
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x148B5CF6),
            blurRadius: 28,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}

class _GhostIconButton extends StatelessWidget {
  const _GhostIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        splashColor: _AppColors.accentMid.withValues(alpha: 0.12),
        highlightColor: _AppColors.accentMid.withValues(alpha: 0.06),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: _AppColors.primary),
        ),
      ),
    );
  }
}

class _PrimaryPlayButton extends StatefulWidget {
  const _PrimaryPlayButton({
    required this.isPlaying,
    required this.onPressed,
  });

  final bool isPlaying;
  final VoidCallback onPressed;

  @override
  State<_PrimaryPlayButton> createState() => _PrimaryPlayButtonState();
}

class _PrimaryPlayButtonState extends State<_PrimaryPlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _PrimaryPlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) _syncPulse();
  }

  void _syncPulse() {
    if (widget.isPlaying) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient =
        widget.isPlaying ? _AppColors.pauseGradient : _AppColors.playGradient;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.isPlaying)
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _AppColors.accentMid.withValues(alpha: 0.35),
                          _AppColors.accentEnd.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: gradient,
                  boxShadow: [
                    BoxShadow(
                      color: _AppColors.accentMid.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: _AppColors.accentEnd.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 10,
                      child: Container(
                        width: 28,
                        height: 10,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.45),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: Icon(
                        widget.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(widget.isPlaying),
                        size: 30,
                        color: Colors.white,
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
}

class _SpeedSelector extends StatelessWidget {
  const _SpeedSelector({
    required this.selected,
    required this.onSelected,
  });

  final double selected;
  final ValueChanged<double> onSelected;

  static const _rates = [0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _AppColors.accentStart.withValues(alpha: 0.06),
            _AppColors.accentEnd.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _AppColors.accentMid.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: _rates.map((rate) {
            final isActive = (selected - rate).abs() < 0.01;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSelected(rate),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? _AppColors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isActive
                        ? const [
                            BoxShadow(
                              color: Color(0x0F000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    rate == 1.0 ? '1×' : '$rate×',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive ? _AppColors.accentMid : _AppColors.muted,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            const Icon(Icons.link_rounded, size: 18, color: _AppColors.faint),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(
                  fontSize: 14,
                  color: _AppColors.primary,
                  letterSpacing: -0.2,
                ),
                decoration: const InputDecoration(
                  hintText: 'Paste URL or video ID',
                  hintStyle: TextStyle(color: _AppColors.faint, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                onSubmitted: onSubmit,
              ),
            ),
            Material(
              color: _AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => onSubmit(controller.text),
                borderRadius: BorderRadius.circular(12),
                splashColor: Colors.white24,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlinePill extends StatelessWidget {
  const _OutlinePill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _AppColors.surface,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        splashColor: const Color(0x0A18181B),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.9),
                Colors.white.withValues(alpha: 0.65),
              ],
            ),
            border: Border.all(
              color: _AppColors.accentMid.withValues(alpha: 0.15),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _AppColors.primary,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
    );
  }
}
