import 'dart:collection';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'history_journal_changes.dart';
import 'local_history_models.dart';
import 'local_history_store.dart';

class LocalHistoryPendingIdentityPromotion {
  const LocalHistoryPendingIdentityPromotion({
    required this.bufferId,
    required this.documentId,
    required this.destinationPath,
    required this.displayName,
    this.acceptedClearEpoch,
    this.operationOwnerId,
  });

  final String bufferId;
  final String documentId;
  final String destinationPath;
  final String displayName;
  final String? acceptedClearEpoch;
  final String? operationOwnerId;

  String get durableOwner => operationOwnerId ?? bufferId;

  LocalHistoryPendingIdentityPromotion atPath(String path) =>
      LocalHistoryPendingIdentityPromotion(
        bufferId: bufferId,
        documentId: documentId,
        destinationPath: p.normalize(path),
        displayName: p.basename(path),
        acceptedClearEpoch: acceptedClearEpoch,
        operationOwnerId: operationOwnerId,
      );

  LocalHistoryPendingIdentityPromotion forBuffer(String id) =>
      LocalHistoryPendingIdentityPromotion(
        bufferId: id,
        documentId: documentId,
        destinationPath: destinationPath,
        displayName: displayName,
        acceptedClearEpoch: acceptedClearEpoch,
        operationOwnerId: operationOwnerId,
      );

  LocalHistoryPendingIdentityPromotion atClearEpoch(String epoch) =>
      LocalHistoryPendingIdentityPromotion(
        bufferId: bufferId,
        documentId: documentId,
        destinationPath: destinationPath,
        displayName: displayName,
        acceptedClearEpoch: epoch,
        operationOwnerId: operationOwnerId,
      );
}

/// Tracks first saves awaiting durable transfer of their untitled history.
/// Only local work can be retried. Entries owned by another live process
/// remain visible for clear and retirement decisions.
final class IdentityPromotionJournal {
  IdentityPromotionJournal({void Function()? onChanged})
    : _pending = JournalMap((_) => onChanged?.call());

  final Map<String, LocalHistoryPendingIdentityPromotion> _pending;
  final _external = <String, LocalHistoryPendingIdentityPromotion>{};
  late final pending = UnmodifiableMapView(_pending);
  late final external = UnmodifiableMapView(_external);

  void stage(LocalHistoryPendingIdentityPromotion promotion) {
    _pending[promotion.bufferId] = promotion;
  }

  LocalHistoryPendingIdentityPromotion? restore(
    LocalHistoryPendingIdentityPromotion promotion, {
    required Set<String> retired,
    required bool Function(String) liveElsewhere,
  }) {
    final durableOwner = promotion.durableOwner;
    if (retired.contains(durableOwner)) return null;
    if (liveElsewhere(durableOwner)) {
      _external[durableOwner] = promotion;
      return null;
    }
    _external.remove(durableOwner);
    final existing = _pending[promotion.bufferId];
    if (existing != null && existing.durableOwner != durableOwner) {
      promotion = promotion.forBuffer(durableOwner);
    }
    stage(promotion);
    return promotion;
  }

  LocalHistoryPendingIdentityPromotion? take(String id) => _pending.remove(id);

  void advanceClearEpoch(String epoch) {
    _pending.updateAll((_, promotion) => promotion.atClearEpoch(epoch));
  }

  void forgetExternal(Set<String> owners) {
    _external.removeWhere((owner, _) => owners.contains(owner));
  }

  Set<String> retireWhere(
    bool Function(LocalHistoryPendingIdentityPromotion) test,
  ) {
    final retired = <String>{};
    _pending.removeWhere((_, promotion) {
      if (!test(promotion)) return false;
      retired.add(promotion.durableOwner);
      return true;
    });
    return retired;
  }

  void clear() {
    _pending.clear();
    _external.clear();
  }
}

Future<LocalHistoryDocument?> stalePromotionOwner(
  LocalHistoryStore store,
  LocalHistoryPendingIdentityPromotion promotion,
) async {
  // Pending promotions are recorded only after a successful first save to a
  // vacant pathname. Older versions did not retire stale pathname owners.
  // Recover those sessions only with evidence that the saved file is still
  // this lineage; never claim a replacement written since that save.
  final snapshot = await store.load();
  final document = snapshot.documents
      .where((d) => d.id == promotion.documentId)
      .firstOrNull;
  if (document == null || !document.untitled || document.currentPath != null) {
    return null;
  }
  final owner = snapshot.documents
      .where(
        (d) =>
            !d.deleted &&
            d.id != document.id &&
            d.currentPath != null &&
            p.equals(d.currentPath!, promotion.destinationPath),
      )
      .firstOrNull;
  if (owner == null || !owner.updatedAt.isBefore(document.updatedAt)) {
    return null;
  }
  final summary = snapshot.revisionsFor(document.id).firstOrNull;
  if (summary == null) return null;
  final revision = await store.readRevision(summary.id);
  if (revision == null) return null;
  try {
    final expected = revision.format.encode(revision.source);
    var offset = 0;
    // Bound the read even if the destination grows during validation.
    await for (final chunk in File(
      promotion.destinationPath,
    ).openRead(0, expected.length + 1)) {
      if (offset + chunk.length > expected.length) return null;
      for (final byte in chunk) {
        if (byte != expected[offset++]) return null;
      }
    }
    return offset == expected.length ? owner : null;
  } on FileSystemException {
    return null;
  }
}
