import 'dart:convert';

import 'identity_promotion_journal.dart';
import 'local_history_models.dart';

/// A single admission-time view of pending and retired history work.
/// Both the durable change check and session writer use the same fields.
final class HistoryJournalSnapshot {
  const HistoryJournalSnapshot({
    required this.pendingIdentityPromotions,
    required this.pendingPathReconciliations,
    required this.retiredPathReconciliationIds,
    required this.retiredDurableWorkOwnerIds,
    required this.pendingSaveAsOperations,
    required this.pendingClearOperations,
    required this.retainedDetachedCaptures,
  });

  final List<LocalHistoryPendingIdentityPromotion> pendingIdentityPromotions;
  final List<LocalHistoryPathReconciliation> pendingPathReconciliations;
  final List<String> retiredPathReconciliationIds;
  final List<String> retiredDurableWorkOwnerIds;
  final List<LocalHistoryPendingSaveAs> pendingSaveAsOperations;
  final List<LocalHistoryPendingClear> pendingClearOperations;
  final List<LocalHistoryRetainedCapture> retainedDetachedCaptures;

  String get fingerprint => jsonEncode({
    'promotions': [
      for (final promotion in pendingIdentityPromotions)
        {
          'owner': promotion.bufferId,
          'document': promotion.documentId,
          'destination': promotion.destinationPath,
          'displayName': promotion.displayName,
          'clearEpoch': promotion.acceptedClearEpoch,
          'operationOwner': promotion.operationOwnerId,
        },
    ],
    'paths': [
      for (final reconciliation in pendingPathReconciliations)
        reconciliation.toJson(),
    ],
    'retiredPaths': retiredPathReconciliationIds,
    'retiredWorkOwners': retiredDurableWorkOwnerIds,
    'clears': [
      for (final operation in pendingClearOperations) operation.toJson(),
    ],
    'saveAs': [
      for (final operation in pendingSaveAsOperations) operation.toJson(),
    ],
    'captures': [
      for (final capture in retainedDetachedCaptures) capture.toJson(),
    ],
  });
}
