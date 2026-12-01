import BITNetworking
import FactoryKit
import Foundation
import Testing
@testable import BITAppAttestation
@testable import BITTestingCore

@Suite(.serialized)
struct AttestationChallengeRepositoryTests {

  // MARK: Lifecycle

  init() {
    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register { { _ in .immediate } }

    repository = AttestationChallengeRepository()
  }

  // MARK: Internal

  @Test
  func fetch_success() async throws {
    mockResponse(code: 200, data: AttestationChallenge.Response.Mock.sampleData)

    let challenge = try await repository.fetch(from: AttestationServiceEndpoint.challenge)

    #expect(challenge == AttestationChallenge.Response.Mock.sample.challenge)
  }

  @Test
  func fetch_failure_throwsNetworkError() async throws {
    mockResponse(code: 500)

    let error = await #expect(throws: NetworkError.self) {
      try await repository.fetch(from: AttestationServiceEndpoint.challenge)
    }

    #expect(error?.status == .internalServerError)
  }

  @Test
  func fetch_invalidPayload_throwsError() async throws {
    mockResponse(code: 200, data: Data())

    await #expect(throws: DecodingError.self) {
      try await repository.fetch(from: AttestationServiceEndpoint.challenge)
    }
  }

  // MARK: Private

  private let repository: AttestationChallengeRepository

  private func mockResponse(code: Int, data: Data = Data()) {
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(code, data)
    }
  }
}
