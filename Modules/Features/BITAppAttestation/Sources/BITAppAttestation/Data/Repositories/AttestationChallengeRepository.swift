import BITNetworking
import FactoryKit
import Foundation
import Moya
import Spyable

// MARK: - AttestationChallengeRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AttestationChallengeRepositoryProtocol: Sendable {
  func fetch(from endpoint: any TargetType) async throws -> AttestationChallenge
}

// MARK: - AttestationChallengeRepository

struct AttestationChallengeRepository: AttestationChallengeRepositoryProtocol {

  // MARK: Internal

  func fetch(from endpoint: any TargetType) async throws -> AttestationChallenge {
    let response = try await networkService.request(endpoint)
    return try JSONDecoder().decode(AttestationChallenge.Response.self, from: response.data).challenge
  }

  // MARK: Private

  @Injected(\NetworkContainer.service) private var networkService: NetworkService

}
