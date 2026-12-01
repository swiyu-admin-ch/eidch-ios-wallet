import Alamofire
import FactoryKit
import Foundation
import Moya
import Network
import OSLog

// MARK: - NetworkContainer

public final class NetworkContainer: SharedContainer {
  public static let shared = NetworkContainer()

  public let manager = ContainerManager()
}

public typealias StubHandler = (TargetType) -> Moya.StubBehavior
public typealias EndpointClosureHandler = (TargetType) -> Endpoint

extension NetworkContainer {

  // MARK: Public

  public var service: Factory<NetworkService> {
    self { NetworkService() }.cached
  }

  public var decoder: Factory<JSONDecoder> {
    self {
      let decoder = JSONDecoder()
      decoder.dateDecodingStrategy = self.dateDecodingStrategy()
      decoder.dataDecodingStrategy = self.dataDecodingStrategy()
      decoder.keyDecodingStrategy = self.keyDecodingStrategy()
      return decoder
    }
  }

  public var dateDecodingStrategy: Factory<JSONDecoder.DateDecodingStrategy> {
    self { .iso8601 }
  }

  public var dataDecodingStrategy: Factory<JSONDecoder.DataDecodingStrategy> {
    self { .base64 }
  }

  public var keyDecodingStrategy: Factory<JSONDecoder.KeyDecodingStrategy> {
    self { .useDefaultKeys }
  }

  public var plugins: Factory<[PluginType]> {
    self { [
      MaxContentLengthPlugin(),
      AnalyticsPlugin(),
    ] }
  }

  public var userAgent: Factory<String> {
    self { NetworkHeader.swiyuWalletUserAgent }
  }

  public var stubClosure: Factory<StubHandler> {
    self { { _ in .never } }
  }

  public var endpointByTargetClosure: Factory<((TargetType) -> EndpointSampleResponse)?> {
    self { nil }
  }

  public var endpointClosure: Factory<EndpointSampleResponse?> {
    self { nil }
  }

  public var connectionTypes: Factory<[NWInterface.InterfaceType]> {
    self { [.wifi, .cellular] }
  }

  public var logger: Factory<Logger> {
    self { Logger(subsystem: "BITNetworking", category: "Network") }.cached
  }

  /// ServerTrustManager is used for certificate pinning
  /// Targets apps must register their own ServerTrustManager (eg. in their AppDelegate)
  public var serverTrustManager: Factory<ServerTrustManager?> {
    self { nil }
  }

  public var timeoutIntervalBetweenDataPackages: Factory<TimeInterval> {
    self { 30 }
  }

  public var timeoutIntervalForTotalRequest: Factory<TimeInterval> {
    self { 60 }
  }

  public func session(timeout: TimeInterval? = nil) -> Session {
    sessionFactory(timeout)
  }

  // MARK: Private

  private var sessionFactory: ParameterFactory<TimeInterval?, Session> {
    self { timeout in
      Session(
        configuration: self.sessionConfiguration(timeout),
        serverTrustManager: self.serverTrustManager())
    }
    .scopeOnParameters
    .cached
  }

  private var sessionConfigurationCache: Factory<URLCache> {
    self { URLCache(memoryCapacity: 0, diskCapacity: 0, directory: nil) }.cached
  }

  private var sessionConfiguration: ParameterFactory<TimeInterval?, URLSessionConfiguration> {
    self { timeout in
      let configuration = URLSessionConfiguration.default
      configuration.timeoutIntervalForRequest = self.timeoutIntervalBetweenDataPackages()
      configuration.timeoutIntervalForResource = timeout ?? self.timeoutIntervalForTotalRequest()
      configuration.headers = [
        .defaultAcceptEncoding,
        .defaultAcceptLanguage,
        .userAgent(self.userAgent()),
      ]
      configuration.requestCachePolicy = .useProtocolCachePolicy
      configuration.urlCache = self.sessionConfigurationCache()
      return configuration
    }
  }

}
