#if DEBUG
import BITClaimsPathPointer
import BITCore
import BITOpenID

extension CompatibleCredential {
  struct Mock {
    static let array: [CompatibleCredential] = [BIT, diploma]
    static let pathFirstName: ClaimsPathPointer = [.string("firstName")]
    static let pathLastName: ClaimsPathPointer = [.string("lastName")]

    // swiftlint: disable all
    static let BIT = CompatibleCredential(
      credential: .Mock.sample,
      requestedPaths: [pathFirstName, pathLastName],
      presentingPaths: [pathFirstName, pathLastName])
    static let BITWithoutKeyBinding = CompatibleCredential(
      credential: .Mock.sampleWithoutKeyBinding,
      requestedPaths: [pathFirstName, pathLastName],
      presentingPaths: [pathFirstName, pathLastName])
    static let diploma = CompatibleCredential(
      credential: .Mock.diploma,
      requestedPaths: [pathLastName],
      presentingPaths: [pathLastName])
    // swiftlint: enable all
  }
}
#endif
