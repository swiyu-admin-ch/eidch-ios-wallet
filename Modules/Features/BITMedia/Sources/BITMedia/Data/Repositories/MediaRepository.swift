import BITCore
import BITDataStore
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
    guard data.count <= Self.maximumDataSize else {
      throw MediaRepositoryError.dataTooLarge(byteCount: data.count)
    }

    let entity = MediaEntity(data: data, type: type.entityType, mimeType: mimeType?.rawValue)
    let storedType = try database.write { realm in
      if let stored = realm.object(ofType: MediaEntity.self, forPrimaryKey: entity.contentHash) {
        return stored.type
      }
      realm.add(entity)
      return entity.type
    }

    if storedType != entity.type {
      throw MediaRepositoryError.mediaTypeMismatch(stored: MediaType(storedType), new: MediaType(entity.type))
    }

    return entity.contentHash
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

  /// Based on https://github.com/realm/realm-core/blob/f8752e180b7f288feadffafdef818068755efe0a/src/realm/array_blob.hpp#L31
  /// max_binary_size = 0xFFFFF8 - Array::header_size; which means that technically we could push up to 16,777,200 bytes safely
  private static let maximumDataSize = 16_777_200

  @Injected(\.dataStore) private var database
}

// MARK: - MediaRepositoryError

enum MediaRepositoryError: AppError {
  case notFound
  case dataTooLarge(byteCount: Int)
  case mediaTypeMismatch(stored: MediaType, new: MediaType)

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
