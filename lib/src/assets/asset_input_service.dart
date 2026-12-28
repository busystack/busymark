import 'dart:async';
import 'package:flutter/services.dart';

import 'asset_limits.dart';
import 'audio_asset_format.dart';

typedef ClipboardMedia = ({
  List<String> files,
  Uint8List? png,
  Uint8List? audio,
});

bool hasPasteableMedia(ClipboardMedia media) {
  final (:files, :png, :audio) = media;
  return files.isNotEmpty ||
      (png != null && png.isNotEmpty) ||
      (audio != null && AudioAssetFormat.identify(audio) != null);
}

class AssetInputService {
  AssetInputService({
    MethodChannel channel = const MethodChannel('com.busymark.app/asset_input'),
  }) : _channel = channel {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  final MethodChannel _channel;
  final _droppedFiles = StreamController<List<String>>.broadcast();

  Stream<List<String>> get droppedFiles => _droppedFiles.stream;

  /// Availability checks and insertion must agree on representation order.
  /// The editor rechecks clipboard ownership after these asynchronous reads.
  Future<ClipboardMedia> readClipboardMedia({
    required bool supportsAudio,
  }) async {
    final files = await readClipboardImageFiles();
    if (files.isNotEmpty) return (files: files, png: null, audio: null);
    final png = await readClipboardImagePng();
    final audio = (png == null || png.isEmpty) && supportsAudio
        ? await readClipboardAudio()
        : null;
    return (files: files, png: png, audio: audio);
  }

  Future<List<String>> readClipboardImageFiles() async {
    try {
      final paths = await _channel.invokeListMethod<String>(
        'readClipboardImageFiles',
      );
      return paths ?? const [];
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  Future<Uint8List?> readClipboardImagePng() async {
    try {
      return await _channel.invokeMethod<Uint8List>('readClipboardImagePng');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<Uint8List?> readClipboardAudio() async {
    try {
      final bytes = await _channel.invokeMethod<Object?>('readClipboardAudio');
      if (bytes is Uint8List &&
          bytes.isNotEmpty &&
          bytes.length <= maximumManagedAssetBytes) {
        return bytes;
      }
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method != 'assetFilesDropped') {
      throw MissingPluginException('Unknown asset input method ${call.method}');
    }
    final paths = (call.arguments as List?)?.whereType<String>().toList(
      growable: false,
    );
    if (paths != null && paths.isNotEmpty && !_droppedFiles.isClosed) {
      _droppedFiles.add(paths);
    }
  }

  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _droppedFiles.close();
  }
}

final busyMarkAssetInputService = AssetInputService();
