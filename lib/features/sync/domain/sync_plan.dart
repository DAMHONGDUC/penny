/// What one sync does, decided from two counters and one flag (no per-record clocks):
/// the cloud's revision (bumped by every device that uploads), the revision this device last saw,
/// and whether this device changed anything since.
enum SyncAction {
  /// Nothing changed on either side.
  nothing,

  /// Only this device changed (or the cloud is empty): its data replaces the cloud copy.
  upload,

  /// Only another device changed: the cloud copy replaces the device data.
  download,

  /// Both changed: records from both sides are kept, this device's copy wins where both have the
  /// same record, and the result goes up. A record deleted on one side may come back.
  merge,
}

abstract final class SyncPlan {
  static SyncAction decide({required int localRev, required int cloudRev, required bool dirty}) {
    if (cloudRev == 0) return SyncAction.upload;
    if (cloudRev == localRev) return dirty ? SyncAction.upload : SyncAction.nothing;

    return dirty ? SyncAction.merge : SyncAction.download;
  }
}
