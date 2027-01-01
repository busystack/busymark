/// A catalog entry for one independently managed pack of optional data.
final class ResourceDescriptor {
  const ResourceDescriptor({
    required this.id,
    required this.packId,
    required this.name,
    required this.locales,
    required this.sourceRevision,
    required this.version,
    required this.files,
    required this.provenance,
    this.license,
    this.engine,
  });

  final String id;
  final String packId;
  final String name;
  final List<String> locales;
  final String sourceRevision;
  final String version;
  final List<ResourceFile> files;
  final Uri provenance;
  final String? license;
  final String? engine;

  int get downloadSize => files.fold(0, (total, file) => total + file.bytes);
  int get installedDataSize => downloadSize;
}

final class ResourceFile {
  const ResourceFile(this.name, this.bytes, this.sha256, {this.source});

  final String name;
  final int bytes;
  final String sha256;
  final Uri? source;
}
