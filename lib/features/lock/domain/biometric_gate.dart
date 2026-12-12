/// Asks the OS to confirm it is the owner (Face ID, fingerprint, or the device passcode).
abstract interface class BiometricGate {
  Future<bool> isAvailable();

  /// True when the owner was confirmed; false when cancelled or refused.
  Future<bool> confirm(String reason);
}
