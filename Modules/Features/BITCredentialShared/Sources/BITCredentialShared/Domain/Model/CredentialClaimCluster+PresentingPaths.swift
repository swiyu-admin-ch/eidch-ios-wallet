import BITClaimsPathPointer
import Foundation

extension CredentialClaimCluster {

  public func filtered(toPresentedPaths presentingPaths: [ClaimsPathPointer]) -> CredentialClaimCluster? {
    if presentingPaths.contains(where: { $0.pointsAtSetOf(path) }) { return self }
    let presentedClaims = claims.filter { claim in
      presentingPaths.contains { $0.pointsAtSetOf(claim.path) }
    }
    let presentedChildClusters = childClusters.compactMap { childCluster in
      childCluster.filtered(toPresentedPaths: presentingPaths)
    }
    guard !presentedClaims.isEmpty || !presentedChildClusters.isEmpty else { return nil }
    return CredentialClaimCluster(
      id: id,
      path: path,
      order: order,
      isSensitive: isSensitive,
      claims: presentedClaims,
      childClusters: presentedChildClusters,
      displays: displays)
  }
}
