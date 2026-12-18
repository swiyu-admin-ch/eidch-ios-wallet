// swiftlint:disable no_direct_standard_out_logs
import Foundation
import SwiftParser
import SwiftSyntax

// MARK: - BITAppErrorDocsGenerator

@main
struct BITAppErrorDocsGenerator {

  // MARK: Internal

  static let appErrorProtocolName = "AppError"
  static let viewModelClassName = "ViewModel"

  static func main() {
    do {
      try run()
    } catch {
      print("❌ \(error.localizedDescription)")
      exit(1)
    }
  }

  // MARK: Private

  private static let documentHeader = """
  # Support Error Catalog

  Generated automatically from source code.

  """

  private static let appErrorData = Data(appErrorProtocolName.utf8)
  private static let viewModelClassNameData = Data(viewModelClassName.utf8)

  private static let excludedFolders = [
    ".build",
    "Pods",
    "Carthage",
    ".git",
    "Tests",
    "swiyuDebugger",
  ]

  private static func run() throws {
    let totalStart = ContinuousClock.now

    let arguments = Array(CommandLine.arguments.dropFirst())
    let root = arguments.first ?? "."

    let absoluteRoot = URL(fileURLWithPath: root).standardizedFileURL.path
    let outputPath = arguments.dropFirst().first ?? "AppErrors.md"
    let absoluteOutput = URL(fileURLWithPath: outputPath).standardizedFileURL.path

    print("\n🔍 Scanning Swift files under: \(absoluteRoot)")

    let (entries, prefixes, missingViewModels) = try collectEntries(under: absoluteRoot)

    print("🚨 Found \(entries.count) error codes")
    print("🏷️ Found \(prefixes.count) screen prefixes\n")

    try validateEntries(entries)
    try validatePrefixes(prefixes, missingViewModels: missingViewModels)

    print("✅ Validation successful\n")

    let documentation = createDocumentation(from: entries, prefixes: prefixes)

    try documentation.write(
      to: URL(fileURLWithPath: absoluteOutput),
      atomically: true,
      encoding: .utf8)

    print("🎉 Documentation written to \(absoluteOutput)")
    print("⏱️ Generated in \(totalStart.duration(to: .now))")
  }

  private static func collectEntries(under rootPath: String) throws -> ([AppErrorEntry], [ErrorPrefixEntry], [String]) {
    let fileManager = FileManager.default

    guard let enumerator = fileManager.enumerator(atPath: rootPath) else {
      print("⚠️ Unable to enumerate files under \(rootPath)")
      return ([], [], [])
    }

    var entries = [AppErrorEntry]()
    var prefixes = [ErrorPrefixEntry]()
    var missingViewModels = [String]()
    var candidateFiles = 0
    var swiftFileCount = 0

    while let file = enumerator.nextObject() as? String {
      let pathComponents = file.split(separator: "/")
      if pathComponents.contains(where: { excludedFolders.contains(String($0)) }) {
        enumerator.skipDescendants()
        continue
      }
      guard file.hasSuffix(".swift") else { continue }

      swiftFileCount += 1
      print("\r📂 Scanned \(swiftFileCount) Swift files...", terminator: "")
      fflush(stdout)

      guard let content = try parseFile(file, rootPath: rootPath) else { continue }
      candidateFiles += 1

      let (newEntries, newPrefixes, newMissingViewModels) = parseContent(from: content)
      entries.append(contentsOf: newEntries)
      prefixes.append(contentsOf: newPrefixes)
      missingViewModels.append(contentsOf: newMissingViewModels)
    }

    print("\n📚 Parsed \(candidateFiles) Swift files that contain \(appErrorProtocolName) or \(viewModelClassName)")

    return (entries, prefixes, missingViewModels)
  }

  private static func parseFile(_ file: String, rootPath: String) throws -> String? {
    let url = URL(fileURLWithPath: rootPath).appendingPathComponent(file)
    let data = try Data(contentsOf: url)
    guard
      data.range(of: appErrorData) != nil ||
      data.range(of: viewModelClassNameData) != nil
    else {
      return nil
    }
    return try String(contentsOf: url)
  }

  private static func parseContent(from content: String) -> ([AppErrorEntry], [ErrorPrefixEntry], [String]) {
    let syntax = Parser.parse(source: content)
    let visitor = AppErrorVisitor(viewMode: .all)
    visitor.walk(syntax)
    return (visitor.entries, visitor.errorPrefixes, visitor.viewModelsMissingInheritance)
  }

  private static func validateEntries(_ entries: [AppErrorEntry]) throws {
    let duplicates = findDuplicates(in: entries, by: \.code)
    guard !duplicates.isEmpty else { return }
    let message = createDuplicateMessage(from: duplicates, type: \.type)
    throw AppErrorDocsGeneratorError.duplicateErrorCodes(message)
  }

  private static func validatePrefixes(_ prefixes: [ErrorPrefixEntry], missingViewModels: [String]) throws {
    if !missingViewModels.isEmpty {
      print(
        """
        ⚠️ \(missingViewModels.count) ViewModels missing \(viewModelClassName):

        \(missingViewModels.sorted().joined(separator: "\n"))

        """)
    }
    let duplicates = findDuplicates(in: prefixes, by: \.prefix)
    guard !duplicates.isEmpty else { return }
    let message = createDuplicateMessage(from: duplicates, type: \.type)
    throw AppErrorDocsGeneratorError.duplicateErrorPrefixes(message)
  }

  private static func findDuplicates<T>(in items: [T], by key: KeyPath<T, String>) -> [String: [T]] {
    Dictionary(grouping: items) { $0[keyPath: key] }
      .filter { $0.value.count > 1 }
  }

  private static func createDuplicateMessage<T>(from duplicates: [String: [T]], type: KeyPath<T, String>) -> String {
    duplicates
      .sorted(by: { $0.key < $1.key })
      .map { key, values in
        "\(key): \(values.map { $0[keyPath: type] }.joined(separator: ", "))"
      }
      .joined(separator: "\n")
  }

  private static func createDocumentation(from entries: [AppErrorEntry], prefixes: [ErrorPrefixEntry]) -> String
  {
    documentHeader
      + createErrorCodeTable(from: entries)
      + "\n"
      + createPrefixTable(from: prefixes)
  }

  private static func createErrorCodeTable(from entries: [AppErrorEntry]) -> String {
    let sorted = entries.sorted { $0.code < $1.code }

    var table = """

    ## Error Catalog

    | Code | Description | Type |
    |------|-------------|------|

    """

    for entry in sorted {
      table += "| \(entry.code) | \(entry.description) | \(entry.type) |\n"
    }
    return table
  }

  private static func createPrefixTable(from prefixes: [ErrorPrefixEntry]) -> String {
    let sorted = prefixes.sorted { $0.prefix < $1.prefix }

    var table = """

    ## Screen Prefix Catalog

    | Prefix | ViewModel |
    |--------|-----------|

    """

    for prefix in sorted {
      table += "| \(prefix.prefix) | \(prefix.type) |\n"
    }
    return table
  }
}

// MARK: - AppErrorDocsGeneratorError

enum AppErrorDocsGeneratorError: LocalizedError {
  case duplicateErrorCodes(String)
  case duplicateErrorPrefixes(String)

  var errorDescription: String? {
    switch self {

    case .duplicateErrorCodes(let details):
      """
      Duplicate support error codes found:
      \(details)
      """

    case .duplicateErrorPrefixes(let details):
      """
      Duplicate screen prefixes found:
      \(details)
      """
    }
  }
}
