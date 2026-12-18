import BITCore
import BITCredential
import BITCredentialShared
import BITOpenID
import BITSwiyuShared
import FactoryKit
import Foundation

// MARK: - DcqlCredentialMatcher

/// Matches credentials against a DCQL query and produces compatible
/// credentials plus the requested fields.
///
/// The flow is:
/// 1) extract raw JSON payloads,
/// 2) ask the shared KMP DCQL matcher for matches and their presenting paths,
/// 3) map the matches back to `VerifiableCredential`.
struct DcqlCredentialMatcher: DcqlCredentialMatcherProtocol {

  // MARK: Internal

  /// Returns compatible credentials for the given DCQL query.
  ///
  func match(credentials: [VerifiableCredential], with dcqlQuery: KMP.DcqlQuery) async throws -> [CompatibleCredential] {
    // 1. Extract raw payloads
    let rawCredentials: [String: VerifiableCredential] = try credentials.compactGroupBy { credential in
      credential.presentableBundleItem.flatMap { String(data: $0.payload, encoding: .utf8) }
    }

    // 2. Ask shared DCQL helper for concrete matches
    let matches = try await payloadMatcher.matches(of: dcqlQuery, in: rawCredentials.mapValues(\.format))

    // 3. Map matches to CompatibleCredential instances
    return matches.compactMap { match in
      rawCredentials[match.payload].map { credential in
        CompatibleCredential(
          credential: credential,
          requestedPaths: match.requestedPaths,
          presentingPaths: match.presentingPaths,
          dcqlQueryId: match.credentialQueryId)
      }
    }
  }

  // MARK: Private

  @Injected(\.dcqlPayloadMatcher) private var payloadMatcher

}
