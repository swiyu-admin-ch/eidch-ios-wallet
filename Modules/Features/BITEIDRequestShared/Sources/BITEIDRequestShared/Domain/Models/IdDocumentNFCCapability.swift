public enum IdDocumentNFCCapability: Equatable, Sendable {
  case always // Document has a NFC chip
  case maybe // Document `can` have a NFC chip
  case never // Document does not have a NFC chip
}
