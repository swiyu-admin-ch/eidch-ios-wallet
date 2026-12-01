import Foundation
import RegexBuilder
import SwiftSyntax

final class AppErrorVisitor: SyntaxVisitor {

  // MARK: Internal

  private(set) var entries = [AppErrorEntry]()
  private(set) var errorPrefixes = [ErrorPrefixEntry]()
  private(set) var viewModelsMissingInheritance = [String]()

  override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
    guard conformsTo(BITAppErrorDocsGenerator.appErrorProtocolName, inheritanceClause: node.inheritanceClause) else { return .skipChildren }
    let newEntries = AppErrorExtractor.extract( typeName: node.name.text, members: node.memberBlock.members)
    entries.append(contentsOf: newEntries)
    return .skipChildren
  }

  override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
    guard conformsTo(BITAppErrorDocsGenerator.appErrorProtocolName, inheritanceClause: node.inheritanceClause) else { return .skipChildren }
    let newEntries = AppErrorExtractor.extract( typeName: node.extendedType.trimmedDescription, members: node.memberBlock.members)
    entries.append(contentsOf: newEntries)
    return .skipChildren
  }

  override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
    processViewModel(typeName: node.name.text, inheritanceClause: node.inheritanceClause, members: node.memberBlock.members)
    return .visitChildren
  }

  // MARK: Private

  private static let viewModelsWhitelist = [
    BITAppErrorDocsGenerator.viewModelClassName,
    "DeferredCredentialViewModel",
  ]

  private func conformsTo(_ typeName: String, inheritanceClause: InheritanceClauseSyntax?) -> Bool {
    guard let inheritanceClause else { return false }
    return inheritanceClause.inheritedTypes.contains {
      $0.type.trimmedDescription
        .split(separator: " ")
        .last
        .map(String.init) == typeName
    }
  }

  private func processViewModel(typeName: String, inheritanceClause: InheritanceClauseSyntax?, members: MemberBlockItemListSyntax) {
    guard conformsTo(BITAppErrorDocsGenerator.viewModelClassName, inheritanceClause: inheritanceClause) else {
      if typeName.hasSuffix(BITAppErrorDocsGenerator.viewModelClassName), !Self.viewModelsWhitelist.contains(typeName) {
        viewModelsMissingInheritance.append(typeName)
      }
      return
    }

    let prefix = ErrorPrefixExtractor.extract(typeName: typeName, members: members)
    errorPrefixes.append(prefix)
  }
}
