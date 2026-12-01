public typealias AttestationChallenge = String

// MARK: - AttestationChallenge.Response

extension AttestationChallenge {
  struct Response: Decodable, Equatable, Sendable {
    let challenge: AttestationChallenge
  }
}
