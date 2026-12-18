import Foundation

public func withAppError<T>(wrappingAs wrappedError: (Error) -> any AppError, _ operation: () throws -> T) throws -> T {
  do {
    return try operation()
  } catch {
    if let appError = error as? any AppError {
      throw appError
    }
    throw wrappedError(error)
  }
}

public func withAppError<T>(wrappingAs wrappedError: (Error) -> any AppError, _ operation: () async throws -> T) async throws -> T {
  do {
    return try await operation()
  } catch {
    if let appError = error as? any AppError {
      throw appError
    }
    throw wrappedError(error)
  }
}
