import BITCore
import Foundation

// MARK: - FetchPackagesError

enum FetchPackagesError: String, AppError {
  case fileNotExisting = "FP000"
  case dataWrongFormat = "FP001"

  var failureReason: String? {
    switch self {
    case .fileNotExisting: "Package dependencies could not be fetched from resource files"
    case .dataWrongFormat: "Package dependencies file has wrong format"
    }
  }
}

// MARK: - FetchPackagesUseCase

struct FetchPackagesUseCase: FetchPackagesUseCaseProtocol {

  // MARK: Lifecycle

  init(filePath: String) {
    self.filePath = filePath
  }

  // MARK: Internal

  func execute() throws -> [PackageDependency] {
    guard let file = Bundle.module.path(forResource: filePath, ofType: "json") else {
      throw FetchPackagesError.fileNotExisting
    }

    let content = try String(contentsOfFile: file)

    if !content.isEmpty {
      let data = Data(content.utf8)
      return try JSONDecoder().decode([PackageDependency].self, from: data)
    }

    throw FetchPackagesError.dataWrongFormat
  }

  // MARK: Private

  private let filePath: String

}
