/// Local sync state of a category record (Offline-First).
enum SyncStatus {
  /// Matches the server copy.
  synced,

  /// Created locally, not yet pushed to the server.
  pendingCreate,

  /// Edited locally, not yet pushed to the server.
  pendingUpdate,

  /// Deleted locally, not yet pushed to the server.
  pendingDelete,
}
