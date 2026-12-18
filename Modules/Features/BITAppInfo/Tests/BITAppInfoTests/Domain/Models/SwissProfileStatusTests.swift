import FactoryKit
import Foundation
import Testing
@testable import BITAppInfo
@testable import BITCore

@Suite(.container)
struct SwissProfileStatusTests {

  @Test
  func comparable_ordersStatusesCorrectly() {
    #expect(SwissProfile.Status(kind: .endOfLife) < SwissProfile.Status(kind: .sunset))
    #expect(SwissProfile.Status(kind: .sunset) < SwissProfile.Status(kind: .deprecated))
    #expect(SwissProfile.Status(kind: .deprecated) < SwissProfile.Status(kind: .current))
  }

  @Test
  func comparable_reverseComparisonsAreCorrect() {
    #expect(SwissProfile.Status(kind: .current) > SwissProfile.Status(kind: .deprecated))
    #expect(SwissProfile.Status(kind: .deprecated) > SwissProfile.Status(kind: .sunset))
    #expect(SwissProfile.Status(kind: .sunset) > SwissProfile.Status(kind: .endOfLife))
  }

  @Test(arguments: SwissProfile.Status.Kind.allCases)
  func comparable_equalValuesAreNeitherLessNorGreater(kind: SwissProfile.Status.Kind) {
    let status = kind.status

    #expect(!(status < status))
    #expect(!(status > status))
  }

  @Test
  func sorted_matchesExpectedOrder() {
    let statuses = SwissProfile.Status.Kind.allCases.map(\.status)

    let result = statuses.sorted()

    #expect(result.map(\.kind) == [.endOfLife, .sunset, .deprecated, .current])
  }

  @Test(arguments: SwissProfile.Status.Kind.allCases)
  func init_success(kind: SwissProfile.Status.Kind) {
    let status = SwissProfile.Status(kind: kind, renewalAttemptInterval: 1)

    #expect(status.kind == kind)
    #expect(status.renewalAttemptInterval == 1)
  }

  @Test(arguments: [
    (SwissProfile.Status.Kind.current, 1.0),
    (.deprecated, 2.0),
    (.sunset, 3.0),
    (.endOfLife, 4.0),
  ])
  func attemptTimeInterval_isVcMigrationTestingEnabled_returnsOverride(kind: SwissProfile.Status.Kind, renewalAttemptInterval: TimeInterval) {
    Container.shared.isVcMigrationTestingEnabled.register { true }

    let status = SwissProfile.Status(kind: kind, renewalAttemptInterval: renewalAttemptInterval)

    #expect(status.attemptInterval == renewalAttemptInterval)
    #expect(status.renewalAttemptInterval == renewalAttemptInterval)
  }

  @Test(arguments: [
    (SwissProfile.Status.Kind.current, TimeInterval.days(7)),
    (.deprecated, .days(5)),
    (.sunset, .days(2)),
    (.endOfLife, .days(1)),
  ])
  func attemptTimeInterval_isVcMigrationTestingDisabled_returnsDefaults(kind: SwissProfile.Status.Kind, expectedAttemptInterval: TimeInterval) {
    Container.shared.isVcMigrationTestingEnabled.register { false }

    let status = SwissProfile.Status(kind: kind, renewalAttemptInterval: 1)

    #expect(status.attemptInterval == expectedAttemptInterval)
    #expect(status.renewalAttemptInterval == 1)
  }

  @Test(arguments: [
    (SwissProfile.Status.Kind.current, TimeInterval.days(7)),
    (.deprecated, .days(5)),
    (.sunset, .days(2)),
    (.endOfLife, .days(1)),
  ])
  func attemptTimeInterval_passingNothing_returnsDefaults(kind: SwissProfile.Status.Kind, expectedAttemptInterval: TimeInterval) {
    let status = SwissProfile.Status(kind: kind)

    #expect(status.attemptInterval == expectedAttemptInterval)
    #expect(status.renewalAttemptInterval == nil)
  }
}
