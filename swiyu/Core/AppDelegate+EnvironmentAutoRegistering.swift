import BITAppAttestation
import BITAppAuth
import BITAppInfo
import BITCore
import BITEIDRequest
import BITHome
import BITNetworking
import BITNonCompliance
import BITOpenID
import BITSettings
import FactoryKit
import Foundation
import Moya

// MARK: - AppDelegate + EnvironmentAutoRegistering

extension AppDelegate: EnvironmentAutoRegistering {
}

// MARK: - EnvironmentAutoRegistering

protocol EnvironmentAutoRegistering {
  func registerEnvironmentValues()
}

extension EnvironmentAutoRegistering {

  // MARK: Internal

  func registerEnvironmentValues() {
    guard let config = EnvironmentConfig.current else { return }
    registerTrustConfiguration(config.trust)
    registerFeatureFlags(config.features)
    registerBaseURLs(config.baseURLs)
    registerNetworking(config.networking)
    registerSchemes(config)
    registerVersionEnforcementConfiguration(config.versionEnforcement, isEnabled: config.features.isVersionEnforcementEnabled)
    registerAttestationConfiguration(config.attestation)
  }

  // MARK: Private

  private func registerTrustConfiguration(_ config: EnvironmentTrustConfiguration) {
    Container.shared.trustRegistryMapping.register { config.registryMapping }
    Container.shared.statusRegistryMapping.register { config.statusRegistryMapping }
    Container.shared.trustRegistryTrustedDids.register { config.trustedDids }
    Container.shared.trustEnvironmentDidRegex.register { config.trustEnvironmentDidRegex }
  }

  private func registerFeatureFlags(_ flags: EnvironmentFeatureFlags) {
    Container.shared.isEIDRequestFeatureEnabled.register { flags.isEIDRequestFeatureEnabled }
    Container.shared.isBetaIdEnabled.register { flags.isBetaIdEnabled }
    Container.shared.isNonComplianceReportEnabled.register { flags.isNonComplianceReportEnabled }
    Container.shared.isProximityEnabled.register { flags.isProximityEnabled }
    Container.shared.isBatchIssuanceEnabled.register { flags.isBatchIssuanceEnabled }
    Container.shared.isOTPSkipEnabled.register { flags.isOTPSkipEnabled }
    Container.shared.isOTPDebugToggleEnabled.register { flags.isOTPDebugToggleEnabled }
    Container.shared.isBackupEnabled.register { flags.isBackupEnabled }
    Container.shared.isVcMigrationTestingEnabled.register { flags.isVcMigrationTestingEnabled }
  }

  private func registerBaseURLs(_ urls: EnvironmentBaseURLs) {
    registerURL(urls.sidBase) { url in
      Container.shared.sidBaseUrl.register { url }
    }
    registerURL(urls.avBase) { url in
      Container.shared.avBaseUrl.register { url }
    }
    registerURL(urls.nonComplianceBase) { url in
      Container.shared.nonComplianceBaseURL.register { url }
    }
    registerURL(urls.avSocket) { url in
      Container.shared.avSocketUrl.register { url }
    }
    registerURL(urls.otpServiceBase) { url in
      Container.shared.otpServiceBaseUrl.register { url }
    }
    registerURL(urls.pushNotification) { url in
      Container.shared.pushNotificationUrl.register { url }
    }
  }

  private func registerNetworking(_ config: EnvironmentNetworkingConfiguration) {
    NetworkContainer.shared.plugins.register { config.plugins }
    NetworkContainer.shared.userAgent.register { config.userAgent }
  }

  private func registerVersionEnforcementConfiguration(_ config: EnvironmentVersionEnforcementConfiguration, isEnabled: Bool) {
    guard isEnabled else {
      Container.shared.fetchVersionEnforcementUseCase.register { DisabledVersionEnforcementUseCase() }
      return
    }

    registerURL(config.serviceURL) { url in
      Container.shared.versionEnforcementUrl.register { url }
      Container.shared.versionEnforcementTrustedDids.register { config.trustedDids }
    }
  }

  private func registerSchemes(_ config: EnvironmentConfig) {
    Container.shared.credentialOfferSchemes.register { config.credentialOfferSchemes }
    Container.shared.presentationSchemes.register { config.presentationSchemes }
  }

  private func registerAttestationConfiguration(_ config: EnvironmentAttestationConfiguration?) {
    guard let config else {
      Container.shared.attestationServiceRepository.register { DisabledAppAttestationRepository() }
      Container.shared.clientAttestationRepository.register { DisabledClientAttestationRepository() }
      return
    }

    registerURL(config.serviceURL) { url in
      Container.shared.attestationServiceUrl.register { url }
    }
    Container.shared.attestationServiceTrustedDids.register { config.trustedDids }
  }

  private func registerURL(_ value: String, register: (URL) -> Void) {
    guard let url = URL(string: value) else { return }
    register(url)
  }
}
