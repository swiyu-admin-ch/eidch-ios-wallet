import BITCore
import FactoryKit
import Foundation
import Realm
import RealmSwift

// MARK: - RealmDataStore

public struct RealmDataStore: RealmDataStoreProtocol {

  // MARK: Public

  public func warmDatabase(using configuration: Realm.Configuration) throws {
    do {
      _ = try Realm(configuration: configuration)
    } catch {
      throw RealmDataStoreError.warmUpFailed(error)
    }
  }

  public func get<T: RealmFetchable>(_ type: T.Type, configuration: Realm.Configuration) throws -> Results<T> {
    do {
      let realm = try Realm(configuration: configuration)
      return realm.objects(type)
    } catch {
      throw RealmDataStoreError.getFailed(error)
    }
  }

  public func get<T: RealmSwiftObject>(_ type: T.Type, forPrimaryKey key: some Any, configuration: Realm.Configuration) throws -> T? {
    do {
      let realm = try Realm(configuration: configuration)
      return realm.object(ofType: type.self, forPrimaryKey: key)
    } catch {
      throw RealmDataStoreError.getFailed(error)
    }
  }

  public func save(_ object: some Object, policy: Realm.UpdatePolicy, configuration: Realm.Configuration) throws {
    do {
      let realm = try Realm(configuration: configuration)
      try realm.write {
        realm.add(object, update: policy)
      }
    } catch {
      throw RealmDataStoreError.saveFailed(error)
    }
  }

  public func save(_ objects: [some Object], policy: Realm.UpdatePolicy, configuration: Realm.Configuration) throws {
    do {
      let realm = try Realm(configuration: configuration)
      try realm.write {
        realm.add(objects, update: policy)
      }
    } catch {
      throw RealmDataStoreError.saveFailed(error)
    }
  }

  public func delete(_ object: some Object, configuration: Realm.Configuration) throws {
    do {
      let realm = try Realm(configuration: configuration)
      try realm.write {
        delete(object, from: realm, configuration: configuration)
      }
    } catch {
      throw RealmDataStoreError.deleteFailed(error)
    }
  }

  public func delete(_ objects: [some Object], configuration: Realm.Configuration) throws {
    do {
      let realm = try Realm(configuration: configuration)
      try realm.write {
        for object in objects {
          delete(object, from: realm, configuration: configuration)
        }
      }
    } catch {
      throw RealmDataStoreError.deleteFailed(error)
    }
  }

  public func delete(_ objects: Results<some Object>, configuration: Realm.Configuration) throws {
    do {
      let realm = try Realm(configuration: configuration)
      try realm.write {
        for object in objects {
          delete(object, from: realm, configuration: configuration)
        }
      }
    } catch {
      throw RealmDataStoreError.deleteFailed(error)
    }
  }

  @discardableResult
  public func write<Result>(configuration: Realm.Configuration, _ block: () throws -> Result) throws -> Result {
    try write(configuration: configuration) { _ in try block() }
  }

  @discardableResult
  public func write<Result>(configuration: Realm.Configuration, _ block: (Realm) throws -> Result) throws -> Result {
    do {
      let realm = try Realm(configuration: configuration)
      return try realm.write { try block(realm) }
    } catch {
      throw RealmDataStoreError.writeFailed(error)
    }
  }

  // MARK: Private

  @Injected(\.contentHasher) private var contentHasher

  /// Content-hashed children are shared by every owner of the same content, so a delete stops at
  /// them instead of cascading into rows another owner still points at.
  private func delete(_ object: some Object, from realm: Realm, configuration: Realm.Configuration) {
    for property in object.objectSchema.properties {
      guard property.objectClassName != nil, property.type != .linkingObjects else { continue }

      if let childObject = object[property.name] as? Object {
        guard !contentHasher.isContentHashed(childObject) else { continue }
        delete(childObject, from: realm, configuration: configuration)
      } else if property.isArray {
        let childList = object.dynamicList(property.name)
        for child in childList where !contentHasher.isContentHashed(child) {
          delete(child, from: realm, configuration: configuration)
        }
      }
    }
    realm.delete(object)
  }
}

// MARK: - RealmDataStoreError

enum RealmDataStoreError: AppError {
  case warmUpFailed(Error)
  case getFailed(Error)
  case saveFailed(Error)
  case deleteFailed(Error)
  case writeFailed(Error)

  // MARK: Internal

  var code: String {
    switch self {
    case .warmUpFailed: "DB000"
    case .getFailed: "DB001"
    case .saveFailed: "DB002"
    case .deleteFailed: "DB003"
    case .writeFailed: "DB004"
    }
  }

  var failureReason: String? {
    switch self {
    case .warmUpFailed(let error): "Could not warm up realm database, reason: \(error.localizedDescription)"
    case .getFailed(let error): "Could not get entity from realm database, reason: \(error.localizedDescription)"
    case .saveFailed(let error): "Could not save entity to realm database, reason: \(error.localizedDescription)"
    case .deleteFailed(let error): "Could not delete entity from realm database, reason: \(error.localizedDescription)"
    case .writeFailed(let error): "Could not write to realm database, reason: \(error.localizedDescription)"
    }
  }

  static func == (lhs: RealmDataStoreError, rhs: RealmDataStoreError) -> Bool {
    switch (lhs, rhs) {
    case (.warmUpFailed, .warmUpFailed): true
    case (.getFailed, .getFailed): true
    case (.saveFailed, .saveFailed): true
    case (.deleteFailed, .deleteFailed): true
    case (.writeFailed, .writeFailed): true
    default: false
    }
  }
}
