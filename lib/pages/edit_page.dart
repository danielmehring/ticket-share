import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/pickers.dart';
import '../data/ticket_data.dart';
import '../data/ticket_store.dart';
import '../l10n/app_localizations.dart';
import '../services/ticket_service.dart';
import 'ticket_video.dart';

class EditPage extends StatefulWidget {
  const EditPage({super.key, required this.service});

  final TicketService service;

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late final Future<void> _loading = _load();
  Uint8List? _code;
  late List<String?> _images;
  late List<String?> _videos;
  late List<String?> _icons;
  late final Map<String, TextEditingController> _texts = {
    for (final field in widget.service.textFields)
      field.id: TextEditingController(),
  };
  late final Map<String, DateTime?> _dates = {
    for (final field in widget.service.dateFields) field.id: null,
  };

  Future<void> _load() async {
    final data = await TicketStore.instance.load(widget.service.id);
    _code = data.code;
    _images = [
      for (var i = 0; i < widget.service.imageCount; i++)
        i < data.imagePaths.length ? data.imagePaths[i] : null,
    ];
    _videos = [
      for (var i = 0; i < widget.service.videoCount; i++)
        i < data.videoPaths.length ? data.videoPaths[i] : null,
    ];
    _icons = [
      for (var i = 0; i < widget.service.iconCount; i++)
        i < data.iconPaths.length ? data.iconPaths[i] : null,
    ];
    for (final MapEntry(:key, :value) in _texts.entries) {
      value.text = data.texts[key] ?? '';
    }
    for (final key in _dates.keys) {
      _dates[key] = data.dates[key];
    }
  }

  Future<void> _save() async {
    await TicketStore.instance.save(
      widget.service.id,
      TicketData(
        code: _code,
        imagePaths: _images,
        videoPaths: _videos,
        iconPaths: _icons,
        texts: {
          for (final MapEntry(:key, :value) in _texts.entries) key: value.text,
        },
        dates: {
          for (final MapEntry(:key, :value) in _dates.entries) key: ?value,
        },
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickImage(int slot) async {
    final path = await pickImage();
    if (path != null) setState(() => _images[slot] = path);
  }

  Future<void> _pickDate(String id) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dates[id] ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _dates[id] = date);
  }

  Future<void> _pickVideo(int slot) async {
    final path = await pickVideo();
    if (path != null) setState(() => _videos[slot] = path);
  }

  Future<void> _pickIcon(int slot) async {
    final path = await pickSvg();
    if (path != null) setState(() => _icons[slot] = path);
  }

  @override
  void dispose() {
    for (final controller in _texts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.service.name),
        actions: [TextButton(onPressed: _save, child: Text(l10n.save))],
      ),
      body: FutureBuilder(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final field in widget.service.textFields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextField(
                    controller: _texts[field.id],
                    decoration: InputDecoration(labelText: field.label(l10n)),
                  ),
                ),
              for (final field in widget.service.dateFields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _DateSlot(
                    label: field.label(l10n),
                    date: _dates[field.id],
                    onPick: () => _pickDate(field.id),
                    onClear: () => setState(() => _dates[field.id] = null),
                  ),
                ),
              for (var i = 0; i < _images.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _ImageSlot(
                    label: l10n.imageN(i + 1),
                    path: _images[i],
                    onPick: () => _pickImage(i),
                    onClear: () => setState(() => _images[i] = null),
                  ),
                ),
              for (var i = 0; i < _videos.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _ImageSlot(
                    label: l10n.videoN(i + 1),
                    path: _videos[i],
                    isVideo: true,
                    onPick: () => _pickVideo(i),
                    onClear: () => setState(() => _videos[i] = null),
                  ),
                ),
              for (var i = 0; i < _icons.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _ImageSlot(
                    label: l10n.iconN(i + 1),
                    path: _icons[i],
                    isIcon: true,
                    onPick: () => _pickIcon(i),
                    onClear: () => setState(() => _icons[i] = null),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ImageSlot extends StatelessWidget {
  const _ImageSlot({
    required this.label,
    required this.path,
    required this.onPick,
    required this.onClear,
    this.isVideo = false,
    this.isIcon = false,
  });

  final String label;
  final String? path;

  /// Video slots show a muted looping preview instead of an image.
  final bool isVideo;

  /// Icon slots hold an SVG file.
  final bool isIcon;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: switch (path) {
            null => ColoredBox(
              color: Colors.black12,
              child: Icon(
                isVideo
                    ? Icons.videocam_outlined
                    : isIcon
                    ? Icons.category_outlined
                    : Icons.image_outlined,
              ),
            ),
            final path when isVideo => ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: 100,
                  child: LoopingVideo(key: ValueKey(path), path: path),
                ),
              ),
            ),
            final path when isIcon => Padding(
              padding: const EdgeInsets.all(16),
              child: SvgPicture.file(File(path)),
            ),
            final path => Image.file(File(path), fit: BoxFit.cover),
          },
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        OutlinedButton(
          onPressed: onPick,
          child: Text(
            path == null
                ? AppLocalizations.of(context).pick
                : AppLocalizations.of(context).replace,
          ),
        ),
        if (path != null)
          IconButton(icon: const Icon(Icons.close), onPressed: onClear),
      ],
    );
  }
}

class _DateSlot extends StatelessWidget {
  const _DateSlot({
    required this.label,
    required this.date,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = this.date;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleMedium),
              if (date != null)
                Text(MaterialLocalizations.of(context).formatMediumDate(date)),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: onPick,
          child: Text(date == null ? l10n.pick : l10n.replace),
        ),
        if (date != null)
          IconButton(icon: const Icon(Icons.close), onPressed: onClear),
      ],
    );
  }
}
