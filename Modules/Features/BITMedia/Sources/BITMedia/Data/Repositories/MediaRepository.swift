import BITCore
import BITEntities
import FactoryKit
import Foundation
import RealmSwift
import Spyable

// MARK: - MediaRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol MediaRepositoryProtocol: Sendable {
  func save(_ data: Data, type: MediaType, mimeType: MimeType?) async throws -> String
  func get(hash: String) async throws -> Media
  func exists(hash: String) async throws -> Bool
}

extension MediaRepositoryProtocol {
  func save(_ data: Data, type: MediaType) async throws -> String {
    try await save(data, type: type, mimeType: nil)
  }
}

// MARK: - MediaRepository

struct MediaRepository: MediaRepositoryProtocol, Sendable {

  // MARK: Internal

  func save(_ data: Data, type: MediaType, mimeType: MimeType?) async throws -> String {
    let entity: MediaEntity
    do {
      entity = try MediaEntity.validated(data: data, type: type.entityType, mimeType: mimeType?.rawValue)
    } catch {
      throw MediaRepositoryError(error)
    }

    let (contentHash, storedType) = try database.write { realm in
      if let existing = realm.object(ofType: MediaEntity.self, forPrimaryKey: entity.contentHash) {
        return (existing.contentHash, existing.type)
      }
      realm.add(entity)
      return (entity.contentHash, entity.type)
    }

    if storedType != type.entityType {
      throw MediaRepositoryError.mediaTypeMismatch(stored: MediaType(storedType), new: type)
    }

    return contentHash
  }

  func get(hash: String) async throws -> Media {
    guard let media = try database.get(MediaEntity.self, forPrimaryKey: hash).map({ Media($0) }) else {
      throw MediaRepositoryError.notFound
    }
    return media
  }

  func exists(hash: String) async throws -> Bool {
    try database.get(MediaEntity.self, forPrimaryKey: hash) != nil
  }

  // MARK: Private

  @Injected(\.dataStore) private var database
}

// MARK: - MediaRepositoryError

enum MediaRepositoryError: AppError {
  case notFound
  case dataTooLarge(byteCount: Int)
  case mediaTypeMismatch(stored: MediaType, new: MediaType)

  // MARK: Lifecycle

  init(_ error: MediaEntityError) {
    switch error {
    case .dataTooLarge(let byteCount): self = .dataTooLarge(byteCount: byteCount)
    }
  }

  // MARK: Internal

  var code: String {
    switch self {
    case .notFound: "ME100"
    case .dataTooLarge: "ME400"
    case .mediaTypeMismatch: "ME401"
    }
  }

  var failureReason: String? {
    switch self {
    case .notFound: "Media not found in database"
    case .dataTooLarge(let byteCount): "Media of \(byteCount) bytes exceeds the database size limit"
    case .mediaTypeMismatch(let storedType, let newType): "Media Type mismatch: stored \(storedType), new \(newType)"
    }
  }
}
