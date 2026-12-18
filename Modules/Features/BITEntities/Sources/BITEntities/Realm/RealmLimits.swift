public enum RealmLimits {
  /// Based on https://github.com/realm/realm-core/blob/f8752e180b7f288feadffafdef818068755efe0a/src/realm/array_blob.hpp#L31
  /// max_binary_size = 0xFFFFF8 - Array::header_size; which means that technically we could push up to 16,777,200 bytes safely
  public static let maximumBinarySize = 16_777_200
}
