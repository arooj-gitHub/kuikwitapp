import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioPlayerMessageWidget extends StatefulWidget {
  final String audioUrl;
  final bool isOutgoing;

  const AudioPlayerMessageWidget({
    super.key,
    required this.audioUrl,
    required this.isOutgoing,
  });

  @override
  State<AudioPlayerMessageWidget> createState() => _AudioPlayerMessageWidgetState();
}

class _AudioPlayerMessageWidgetState extends State<AudioPlayerMessageWidget> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player.onPositionChanged.listen((pos) {
      if (mounted) {
        setState(() {
          _position = pos;
        });
      }
    });

    _player.onDurationChanged.listen((dur) {
      if (mounted) {
        setState(() {
          _duration = dur;
        });
      }
    });

    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _togglePlayback() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play(UrlSource(widget.audioUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: widget.isOutgoing ? Colors.white.withOpacity(0.2) : Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _togglePlayback,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.isOutgoing ? Colors.white.withOpacity(0.3) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 18,
                  color: widget.isOutgoing ? Colors.white : const Color(0xFF4D1277),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF2196F3),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: widget.isOutgoing ? Colors.white.withOpacity(0.4) : Colors.grey[400],
                borderRadius: BorderRadius.circular(1.5),
              ),
              child: _duration.inMilliseconds > 0
                  ? Stack(
                      children: [
                        FractionallySizedBox(
                          widthFactor: (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: widget.isOutgoing ? Colors.white : const Color(0xFF4D1277),
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: widget.isOutgoing ? Colors.white.withOpacity(0.4) : Colors.grey[400],
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
