/// Where the user's data lives (PLAN.md §2.3). Null until chosen on first launch.
enum StorageMode {
  local,
  cloud;

  /// Cloud sync needs the Firebase projects; until they exist only local can be chosen.
  bool get available => this == StorageMode.local;
}
