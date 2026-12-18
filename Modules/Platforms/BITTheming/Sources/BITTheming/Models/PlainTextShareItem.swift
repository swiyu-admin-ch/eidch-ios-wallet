import SwiftUI
import UniformTypeIdentifiers

// MARK: - PlainTextShareItem

public struct PlainTextShareItem: Transferable {

  // MARK: Lifecycle

  public init(text: String, fileName: String) {
    self.text = text
    self.fileName = fileName
  }

  // MARK: Public

  public static var transferRepresentation: some TransferRepresentation {
    FileRepresentation(exportedContentType: .plainText) { item in
      let url = FileManager.default.temporaryDirectory.appendingPathComponent(item.fileName)
      try item.text.write(to: url, atomically: true, encoding: .utf8)
      return SentTransferredFile(url)
    }
  }

  public let text: String
  public let fileName: String
}
