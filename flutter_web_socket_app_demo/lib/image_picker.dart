import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

// Adapted from https://github.com/flutter/packages/tree/main/packages/image_picker/image_picker/example
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'Image Picker Demo', home: MyHomePage());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _picker = ImagePicker();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _quality = TextEditingController();
  XFile? _image;
  VideoPlayerController? _video;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _pick();
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    _width.dispose();
    _height.dispose();
    _quality.dispose();
    super.dispose();
  }

  Future<void> _pick({ImageSource? source, bool video = false}) async {
    if (source != null && !video && (!await _imageOptions() || !mounted))
      return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      XFile? file;
      if (source == null) {
        final lost = await _picker.retrieveLostData();
        if (lost.isEmpty) return;
        if (lost.exception != null) throw lost.exception!;
        file = lost.file;
        video = lost.type == RetrieveType.video;
      } else if (video) {
        file = await _picker.pickVideo(
          source: source,
          maxDuration: const Duration(seconds: 10),
        );
      } else {
        file = await _picker.pickImage(
          source: source,
          maxWidth: double.tryParse(_width.text),
          maxHeight: double.tryParse(_height.text),
          imageQuality: int.tryParse(_quality.text),
        );
      }
      if (file == null || !mounted) return;
      final previous = _video;
      setState(() {
        _image = video ? null : file;
        _video = null;
      });
      await previous?.dispose();
      if (!mounted || !video) return;
      final controller = kIsWeb
          ? VideoPlayerController.networkUrl(Uri.parse(file.path))
          : VideoPlayerController.file(File(file.path));
      _video = controller;
      await controller.initialize();
      if (!mounted) return;
      await controller.setLooping(true);
      if (kIsWeb) await controller.setVolume(0);
      if (mounted) await controller.play();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _preview() {
    if (_busy) return const CircularProgressIndicator();
    if (_error != null) return Text(_error!);
    if (_video case final controller?) {
      return AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: VideoPlayer(controller),
      );
    }
    if (_image case final image?) {
      return kIsWeb ? Image.network(image.path) : Image.file(File(image.path));
    }
    return const Text('You have not yet picked an image.');
  }

  Widget _button(
    String label,
    IconData icon,
    ImageSource source, {
    bool video = false,
  }) {
    return FloatingActionButton(
      heroTag: label,
      tooltip: label,
      backgroundColor: video ? Colors.red : null,
      onPressed: _busy ? null : () => _pick(source: source, video: video),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Picker Example')),
      body: Center(child: _preview()),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _button(
            'Pick Image from gallery',
            Icons.photo_library,
            ImageSource.gallery,
          ),
          _button('Take a Photo', Icons.camera_alt, ImageSource.camera),
          _button(
            'Pick Video from gallery',
            Icons.video_library,
            ImageSource.gallery,
            video: true,
          ),
          _button(
            'Take a Video',
            Icons.videocam,
            ImageSource.camera,
            video: true,
          ),
        ],
      ),
    );
  }

  Future<bool> _imageOptions() async {
    final form = GlobalKey<FormState>();
    Widget field(String label, TextEditingController controller) {
      final quality = controller == _quality;
      return TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !quality),
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          if (value == null || value.isEmpty) return null;
          if (quality) {
            final number = int.tryParse(value);
            return number != null && number >= 0 && number <= 100
                ? null
                : 'Enter 0 to 100';
          }
          final number = double.tryParse(value);
          return number != null && number.isFinite && number > 0
              ? null
              : 'Enter a positive size';
        },
      );
    }

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: const Text('Add optional parameters'),
            content: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field('Max width', _width),
                  field('Max height', _height),
                  field('Quality', _quality),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: () {
                  if (form.currentState!.validate())
                    Navigator.pop(context, true);
                },
                child: const Text('PICK'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
