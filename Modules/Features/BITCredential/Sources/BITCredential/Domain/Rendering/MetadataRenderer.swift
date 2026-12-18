import BITAnyCredentialFormat
import BITClaimsPathPointer
import BITCore
import BITCredentialShared
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - MetadataRendererProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol MetadataRendererProtocol: Sendable {
  func displays(for configuration: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported) -> [CredentialDisplay]
  func clusters(for claims: JSON, configuration: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported) throws -> [CredentialClaimCluster]
}

// MARK: - MetadataRenderer

struct MetadataRenderer: MetadataRendererProtocol {

  // MARK: Internal

  func displays(for configuration: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported) -> [CredentialDisplay] {
    createCredentialDisplays(from: configuration.credentialMetadata?.display)
  }

  func clusters(for claims: JSON, configuration: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported) throws -> [CredentialClaimCluster] {
    try [createCluster(from: claims, metadataClaims: configuration.credentialMetadata?.claims ?? [])]
  }

  // MARK: Private

  @Injected(\.imageValidator) private var imageValidator: ImageValidatorProtocol
  @Injected(\.valueTypeResolver) private var valueTypeResolver: ValueTypeResolverProtocol

  private func createCluster(
    from object: JSON,
    metadataClaims: [CredentialIssuerMetadata.CredentialMetadata.Claim],
    path: ClaimsPathPointer = [],
    order: Int? = nil) throws
    -> CredentialClaimCluster
  {
    let elements = try Array(object).compactMap { entry in
      let path = path + [.string(entry.key)]
      return try createElement(
        from: entry.value,
        path: path,
        metadataClaims: metadataClaims,
        order: getOrder(for: path, in: metadataClaims))
    }

    return CredentialClaimCluster(
      path: path,
      order: order ?? Int(Int16.max),
      claims: elements.compactMap(\.claim),
      childClusters: elements.compactMap(\.cluster),
      displays: createClusterDisplays(for: path, metadataClaims: metadataClaims))
  }

  private func createArrayCluster(
    from array: [Any],
    metadataClaims: [CredentialIssuerMetadata.CredentialMetadata.Claim],
    path: ClaimsPathPointer,
    order: Int) throws
    -> CredentialClaimCluster
  {
    let arrayPath = path + [.null]
    let elements = try array.enumerated().map { index, element in
      try createElement(
        from: element,
        path: path + [.index(index)],
        metadataClaims: metadataClaims,
        order: index)
    }

    return CredentialClaimCluster(
      path: arrayPath,
      order: order,
      claims: elements.compactMap(\.claim),
      childClusters: elements.compactMap(\.cluster),
      displays: createClusterDisplays(for: arrayPath, metadataClaims: metadataClaims))
  }

  private func createElement(
    from element: Any,
    path: ClaimsPathPointer,
    metadataClaims: [CredentialIssuerMetadata.CredentialMetadata.Claim],
    order: Int) throws
    -> GeneratedElement
  {
    if let object = element as? JSON {
      return try .cluster(createCluster(
        from: object,
        metadataClaims: metadataClaims,
        path: path,
        order: order))
    }

    if let array = element as? [Any] {
      return try .cluster(createArrayCluster(
        from: array,
        metadataClaims: metadataClaims,
        path: path,
        order: order))
    }

    let metadataClaim = getMetadataClaim(for: path, metadataClaims)
    return try .claim(createClaim(
      from: element,
      path: path,
      metadataClaim: metadataClaim,
      order: order))
  }

  private func getMetadataClaim(
    for path: ClaimsPathPointer,
    _ metadataClaims: [CredentialIssuerMetadata.CredentialMetadata.Claim])
    -> CredentialIssuerMetadata.CredentialMetadata.Claim?
  {
    metadataClaims.first(where: { metadataClaim in
      metadataClaim.path.last != .null && metadataClaim.path.pointsAtSetOf(path, enforceLength: true)
    })
  }

  private func createClaim(
    from value: Any,
    path: ClaimsPathPointer,
    metadataClaim: CredentialIssuerMetadata.CredentialMetadata.Claim?,
    order: Int) throws
    -> CredentialClaim
  {
    let valueType = valueTypeResolver(value) ?? .string
    let claimValue = getClaimValue(from: value, valueType: valueType)

    if valueType.isImage, let claimValue {
      try imageValidator.validate(base64Image: claimValue, against: valueType)
    }

    return CredentialClaim(
      path: path,
      value: claimValue,
      valueType: valueType.rawValue,
      order: order,
      displays: createClaimDisplays(from: metadataClaim?.display))
  }

  private func createClaimDisplays(from displays: [CredentialIssuerMetadata.CredentialMetadata.Claim.Display]?) -> [CredentialClaimDisplay] {
    displays?.map { display in
      CredentialClaimDisplay(locale: display.locale, name: display.name)
    } ?? []
  }

  private func createCredentialDisplays(from displays: [CredentialIssuerMetadata.CredentialMetadata.Display]?) -> [CredentialDisplay] {
    displays?.map { display in
      CredentialDisplay(
        name: display.name,
        backgroundColor: display.backgroundColor,
        locale: display.locale ?? UserLocale.defaultLocaleIdentifier,
        logoAltText: display.logo?.altText,
        logoBase64: display.logo?.url?.dataURLData,
        summary: display.description)
    } ?? []
  }

  private func getOrder(for path: ClaimsPathPointer, in claims: [CredentialIssuerMetadata.CredentialMetadata.Claim]) -> Int {
    claims.firstIndex(where: { $0.path.removedTrailingNull.pointsAtSetOf(path, enforceLength: true) }) ?? Int(Int16.max)
  }

  private func getClaimValue(from value: Any, valueType: ValueType) -> String? {
    let primitiveString = JsonPrimitive(value)?.stringValue

    if
      valueType.isImage,
      let primitiveString,
      let imageValue = URL(string: primitiveString)?.dataURLDataString
    {
      return imageValue
    }

    return primitiveString
  }

  private func createClusterDisplays(for path: ClaimsPathPointer, metadataClaims: [CredentialIssuerMetadata.CredentialMetadata.Claim]) -> [ClusterDisplay]
  {
    let metadataClaim = metadataClaims.first(where: { $0.path.removedTrailingNull == path.removedTrailingNull })

    return metadataClaim?.display?.compactMap { display in
      guard let name = display.name else {
        return nil
      }
      return ClusterDisplay(locale: display.locale ?? UserLocale.defaultLocaleIdentifier, name: name)
    } ?? []
  }
}
