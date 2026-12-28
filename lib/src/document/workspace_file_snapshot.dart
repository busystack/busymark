import 'text_format_metadata.dart';

class WorkspaceFileSnapshot {
  const WorkspaceFileSnapshot({
    required this.modifiedAt,
    required this.size,
    required this.contentHash,
  });

  final DateTime modifiedAt;
  final int size;
  final String contentHash;

  bool differsFrom(WorkspaceFileSnapshot other) {
    if (contentHash.isNotEmpty && other.contentHash.isNotEmpty) {
      return contentHash != other.contentHash;
    }
    return modifiedAt != other.modifiedAt || size != other.size;
  }

  Map<String, Object?> toJson() => {
    'modifiedAt': modifiedAt.toIso8601String(),
    'size': size,
    'contentHash': contentHash,
  };

  factory WorkspaceFileSnapshot.fromJson(Map<String, Object?> json) {
    return WorkspaceFileSnapshot(
      modifiedAt:
          DateTime.tryParse(json['modifiedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      size: (json['size'] as num?)?.toInt() ?? 0,
      contentHash: json['contentHash']?.toString() ?? '',
    );
  }
}

/// Carries the snapshot of the exact bytes that could not be decoded.
/// Destructive operations can validate that source without retaining it as text.
class WorkspaceFileDecodingException extends FormatException {
  WorkspaceFileDecodingException(FormatException cause, this.snapshot)
    : super(cause.message, cause.source, cause.offset);

  final WorkspaceFileSnapshot snapshot;
}

class WorkspaceFileLoad {
  const WorkspaceFileLoad({
    required this.text,
    required this.snapshot,
    this.format = TextFormatMetadata.utf8Lf,
  });

  final String text;
  final WorkspaceFileSnapshot snapshot;
  final TextFormatMetadata format;
}

bool sameFileSnapshot(
  WorkspaceFileSnapshot? first,
  WorkspaceFileSnapshot? second,
) {
  if (identical(first, second)) {
    return true;
  }
  return first != null && second != null && !first.differsFrom(second);
}
