import BITAnyCredentialFormat
import BITClaimsPathPointer
import BITCredential
import BITCredentialShared
import BITOpenID
import BITSwiyuShared
import FactoryKit
import Foundation

// MARK: - DcqlPayloadMatcher

struct DcqlPayloadMatcher: DcqlPayloadMatcherProtocol {

  // MARK: Internal

  func matches(of dcqlQuery: KMP.DcqlQuery, in payloads: [String: CredentialFormat]) async throws -> [DcqlPayloadMatch] {
    guard !payloads.isEmpty else {
      return []
    }

    let matches = DcqlSupport().matchDcqlCredentials(query: dcqlQuery, credentialPayloads: Array(payloads.keys))

    var payloadMatches = [DcqlPayloadMatch]()
    for match in matches {
      guard let format = payloads[match.credentialPayload] else {
        continue
      }

      let requestedPaths = resolveRequestedPaths(claimValues: match.claimValues)
      guard !requestedPaths.isEmpty else {
        continue
      }
      let presentingPaths = try await getPresentingPaths(for: requestedPaths, payload: match.credentialPayload, format: format)
      payloadMatches.append(DcqlPayloadMatch(
        payload: match.credentialPayload,
        credentialQueryId: match.credentialQueryId,
        requestedPaths: requestedPaths,
        presentingPaths: presentingPaths))
    }

    return payloadMatches
  }

  // MARK: Private

  @Injected(\.createAnyCredentialUseCase) private var createAnyCredentialUseCase

  private func resolveRequestedPaths(claimValues: [DcqlClaimValue]) -> [ClaimsPathPointer] {
    claimValues.compactMap { claimValue in
      claimValue.paths.map(\.toClaimsPathPointerElement)
    }
  }

  private func getPresentingPaths(for requestedPaths: [ClaimsPathPointer], payload: String, format: CredentialFormat) async throws -> [ClaimsPathPointer] {
    let anyCredential = try await createAnyCredentialUseCase.execute(from: Data(payload.utf8), format: format)
    return anyCredential.getPresentingPaths(for: requestedPaths)
  }

}

extension KMP.PointerPart {
  fileprivate var toClaimsPathPointerElement: ClaimsPathPointerElement {
    switch onEnum(of: self) {
    case .string(let value):
      .string(value.v1)
    case .index(let value):
      .index(Int(value.v1))
    case .null:
      .null
    }
  }
}
