/// The object expected at [to] after publication is either the moved source
/// or the staged replacement. Paths are canonical application paths.
final class FilePublication {
  const FilePublication.move(this.from, this.to, {this.observed = false})
    : staged = null;
  const FilePublication.replace(String path, String candidate)
    : from = path,
      to = path,
      staged = candidate,
      observed = false;
  const FilePublication.rewrite(this.from, this.to)
    : staged = to,
      observed = false;

  final String from, to;
  final String? staged;
  final bool observed;
}

/// Enclose only the operation which transfers ownership, including rollback.
typedef GuardFilePublication =
    Future<T> Function<T>(
      List<FilePublication> changes,
      Future<T> Function() publish,
    );

Future<T> publishDirectly<T>(
  List<FilePublication> changes,
  Future<T> Function() publish,
) => publish();
