import 'identity_promotion_journal.dart';
import 'local_history_models.dart';

/// A single admission-time view of pending and retired history work.
/// Only the session writer needs materialized journal entries.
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
}
