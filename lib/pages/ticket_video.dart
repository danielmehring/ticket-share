import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../l10n/app_localizations.dart';
import '../services/ticket_service.dart';
import 'image_placeholder.dart';
import 'ticket_loader.dart';

/// Video [index] of [service]'s saved ticket, playing muted on a loop, or a
/// placeholder if that video isn't set yet. Loads the ticket data itself,
/// so it can be used anywhere.
///
/// Takes the width it's given, so inside a Row wrap it in a SizedBox or
/// Expanded.
class TicketVideo extends StatelessWidget {
  const TicketVideo({super.key, required this.service, required this.index});

  final TicketService service;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TicketLoader(
      service: service,
      builder: (context, data) => switch (index < data.videoPaths.length
          ? data.videoPaths[index]
          : null) {
        final path? => LoopingVideo(
          path: path,
          placeholderSize: service.videoSize(index),
        ),
        null => ImagePlaceholder(
          size: service.videoSize(index),
          label: AppLocalizations.of(context).videoPlaceholder(index + 1),
        ),
      },
    );
  }
}

/// Plays the video file at [path] muted and on a loop.
class LoopingVideo extends StatefulWidget {
  const LoopingVideo({
    super.key,
    required this.path,
    this.placeholderSize = const Size(1080, 1920),
  });

  final String path;

  /// Aspect ratio used until the video has loaded, so the layout doesn't jump.
  final Size placeholderSize;

  @override
  State<LoopingVideo> createState() => _LoopingVideoState();
}

class _LoopingVideoState extends State<LoopingVideo> {
  late VideoPlayerController _controller;

  /// Set if the video couldn't be loaded, e.g. unsupported codec.
  Object? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(LoopingVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _controller.dispose();
      _init();
    }
  }

  void _init() {
    final controller = _controller = VideoPlayerController.file(
      File(widget.path),
    );
    _error = null;
    _start(controller);
  }

  Future<void> _start(VideoPlayerController controller) async {
    try {
      await controller.initialize();
      // Ignore if the path changed or the widget left in the meantime.
      if (!mounted || controller != _controller) return;
      // Applied after initialize so every platform picks them up.
      await controller.setLooping(true);
      await controller.setVolume(0);
      // Native looping is unreliable on some platforms/files, so also
      // restart by hand when playback reaches the end.
      controller.addListener(() => _restartIfFinished(controller));
      await controller.play();
      if (mounted) setState(() {}); // show video with its real aspect ratio
    } catch (e) {
      debugPrint('LoopingVideo: could not play ${widget.path}: $e');
      if (mounted && controller == _controller) setState(() => _error = e);
    }
  }

  void _restartIfFinished(VideoPlayerController controller) {
    final value = controller.value;
    if (!value.isInitialized ||
        value.isPlaying ||
        value.duration == Duration.zero) {
      return;
    }
    if (value.isCompleted || value.position >= value.duration) {
      controller
        ..seekTo(Duration.zero)
        ..play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.value;
    return AspectRatio(
      aspectRatio: value.isInitialized
          ? value.aspectRatio
          : widget.placeholderSize.aspectRatio,
      child: switch (_error) {
        _? => const ColoredBox(
          color: Colors.black12,
          child: Icon(Icons.error_outline),
        ),
        null when value.isInitialized => VideoPlayer(_controller),
        null => const ColoredBox(color: Colors.black12),
      },
    );
  }
}
