import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

typedef _StatxNative =
    Int32 Function(Int32, Pointer<Utf8>, Int32, Uint32, Pointer<Uint8>);
typedef _StatxDart = int Function(int, Pointer<Utf8>, int, int, Pointer<Uint8>);

typedef _HandleNative =
    Int32 Function(
      Int32,
      Pointer<Utf8>,
      Pointer<Uint32>,
      Pointer<Int32>,
      Int32,
    );
typedef _HandleDart =
    int Function(int, Pointer<Utf8>, Pointer<Uint32>, Pointer<Int32>, int);

/// Durable identity across rename, including birth time when supported. The
/// fixed 256-byte Linux statx ABI comes from linux/uapi/linux/stat.h; unlike
/// struct stat, its offsets do not vary between supported Linux architectures.
final class LinuxFileIdentity {
  LinuxFileIdentity._();
  static final _StatxDart? _statx = _load();
  static _StatxDart? _load() {
    if (!Platform.isLinux) return null;
    try {
      return DynamicLibrary.open(
        'libc.so.6',
      ).lookupFunction<_StatxNative, _StatxDart>('statx');
    } on ArgumentError {
      return null;
    }
  }

  /// Unsupported identity inspection returns null. Recovery must fail closed
  /// rather than infer identity from a pathname or matching document bytes.
  static String? read(String path) => version(path)?.identity;

  /// Long-lived references cannot trust an inode alone after unlink. Prefer
  /// birth time. Where statx omits it, request the filesystem's opaque file
  /// handle, which distinguishes generations on exportable filesystems.
  /// Never upgrade a saved bare inode by inspecting today's occupant.
  static String? durable(String path) {
    final entry = version(path);
    if (entry == null) return null;
    return durableIdentity(entry, () {
      final handle = _fileHandle(path);
      return handle != null && version(path) == entry ? handle : null;
    });
  }

  static String? durableIdentity(
    LinuxFileVersion entry,
    String? Function() handle,
  ) {
    if (entry.identity != entry.inodeIdentity) return entry.identity;
    final opaque = handle();
    return opaque == null || opaque.isEmpty
        ? null
        : '${entry.inodeIdentity}:handle:$opaque';
  }

  static bool isDurable(String? identity) =>
      identity != null && identity.split(':').length >= 5;

  static final _HandleDart? _handle = _loadHandle();
  static _HandleDart? _loadHandle() {
    if (!Platform.isLinux) return null;
    try {
      return DynamicLibrary.open(
        'libc.so.6',
      ).lookupFunction<_HandleNative, _HandleDart>('name_to_handle_at');
    } on ArgumentError {
      return null;
    }
  }

  static String? _fileHandle(String path) {
    final call = _handle;
    if (call == null) return null;
    // Linux fcntl.h struct file_handle: byte count, type and opaque payload.
    // The per-mount ID is intentionally excluded. Device checks remain separate.
    const maximum = 128;
    final handle = calloc<Uint32>(2 + maximum ~/ 4);
    final mount = calloc<Int32>();
    final name = path.toNativeUtf8();
    try {
      handle[0] = maximum;
      if (call(-100, name, handle, mount, 0) != 0 ||
          handle[0] == 0 ||
          handle[0] > maximum) {
        return null;
      }
      return base64Url.encode(
        (handle + 1).cast<Uint8>().asTypedList(4 + handle[0]),
      );
    } finally {
      malloc.free(name);
      calloc.free(handle);
      calloc.free(mount);
    }
  }

  static LinuxFileVersion? version(String path, {bool followLinks = false}) {
    final statx = _statx;
    if (statx == null) return null;
    final nativePath = path.toNativeUtf8();
    final buffer = calloc<Uint8>(256);
    try {
      // AT_FDCWD, AT_SYMLINK_NOFOLLOW, STATX_BASIC_STATS | STATX_BTIME.
      if (statx(-100, nativePath, followLinks ? 0 : 0x100, 0xfff, buffer) !=
          0) {
        throw FileSystemException('Cannot inspect filesystem identity', path);
      }
      final data = ByteData.sublistView(buffer.asTypedList(256));
      final mask = data.getUint32(0, Endian.host);
      if (mask & 0x100 == 0) return null; // STATX_INO must be real.
      final major = data.getUint32(0x88, Endian.host);
      final minor = data.getUint32(0x8c, Endian.host);
      final inode = data.getUint64(0x20, Endian.host);
      final birth = mask & 0x800 == 0
          ? ''
          : ':${data.getInt64(0x50, Endian.host)}:${data.getUint32(0x58, Endian.host)}';
      (int, int) timestamp(int offset) => (
        data.getInt64(offset, Endian.host),
        data.getUint32(offset + 8, Endian.host),
      );
      final inodeIdentity = '$major:$minor:$inode';
      return (
        identity: '$inodeIdentity$birth',
        inodeIdentity: inodeIdentity,
        mode: data.getUint16(0x1c, Endian.host),
        size: data.getUint64(0x28, Endian.host),
        modified: timestamp(0x70),
        changed: timestamp(0x60),
      );
    } finally {
      calloc.free(buffer);
      malloc.free(nativePath);
    }
  }
}

typedef LinuxFileVersion = ({
  String identity,
  String inodeIdentity,
  int mode,
  int size,
  (int, int) modified,
  (int, int) changed,
});
