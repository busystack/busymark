import 'dart:async';

import 'asset_ingestion_service.dart';

class ImageAssetTransaction {
  ImageAssetTransaction({required this.service, required this.request});

  final AssetIngestionService service;
  final AssetIngestionRequest request;
  final List<IngestedAsset> _assets = [];
  bool _closed = false;

  void register(IngestedAsset asset) {
    if (_assets.any((candidate) => identical(candidate, asset))) return;
    if (_closed) {
      unawaited(service.rollback(asset));
      return;
    }
    _assets.add(asset);
  }

  IngestedAsset? assetForMarkdownPath(String markdownPath) {
    for (final asset in _assets.reversed) {
      if (asset.markdownPath == markdownPath) return asset;
    }
    return null;
  }

  Future<IngestedAsset> ingestSelectedImage(String sourcePath) async {
    final asset = await service.ingestFile(
      sourcePath: sourcePath,
      request: request,
      origin: AssetIngestionOrigin.imagePicker,
    );
    if (_closed) {
      await service.rollback(asset);
      return asset;
    }
    register(asset);
    return asset;
  }

  Future<void> rollbackAll() async {
    if (_closed) return;
    _closed = true;
    await service.rollbackAll(_assets);
  }

  Future<void> commitSelected(IngestedAsset? selected) async {
    if (_closed) return;
    _closed = true;
    Object? finalizationError;
    StackTrace? finalizationStack;
    if (selected != null &&
        _assets.any((asset) => identical(asset, selected))) {
      try {
        await service.commit(selected);
      } on Object catch (error, stack) {
        // The document already references this file. Preserve the file and
        // its pending record; only unused alternatives remain rollback-safe.
        finalizationError = error;
        finalizationStack = stack;
      }
    }
    await service.rollbackAll(
      _assets.where((asset) => !identical(asset, selected)),
    );
    if (finalizationError != null) {
      Error.throwWithStackTrace(finalizationError, finalizationStack!);
    }
  }
}
