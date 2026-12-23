/// Where the sync stands, for the account card.
enum SyncStatus {
  /// Not signed in, Firebase not set up, or sample data on: nothing syncs.
  off,
  idle,
  running,

  /// The unlock claims ran out; the next sync needs Face ID, so only "Sync now" does it.
  needsUnlock,
  failed,
}

/// How one sync, started by the user, ended.
enum SyncOutcome {
  synced,
  cancelled,
  offline,
  needsSignIn,

  /// The phone has no fingerprint or strong face to lock the device key with.
  needsBiometrics,
  failed,
}

final class SyncState {
  const SyncState({required this.status, this.lastAt});

  final SyncStatus status;

  /// When this device last finished a sync.
  final DateTime? lastAt;

  SyncState copyWith({SyncStatus? status, DateTime? lastAt}) => SyncState(status: status ?? this.status, lastAt: lastAt ?? this.lastAt);
}
