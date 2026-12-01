import SwiftSyntax

struct ErrorPrefixExtractor {

  // MARK: Internal

  static func extract(typeName: String, members: MemberBlockItemListSyntax) -> ErrorPrefixEntry {
    guard let prefix = extractProperty(named: "errorPrefix", from: members) else {
      let prefix = typeName.replacing(BITAppErrorDocsGenerator.viewModelClassName, with: "").filter(\.isUppercase)
      return ErrorPrefixEntry(prefix: prefix, type: typeName)
    }
    return ErrorPrefixEntry(prefix: prefix, type: typeName)
  }

  // MARK: Private

  private static func extractProperty(named propertyName: String, from members: MemberBlockItemListSyntax) -> String? {
    let variables = members.compactMap { $0.decl.as(VariableDeclSyntax.self) }

    for variable in variables {
      guard
        variable.modifiers.contains(where: { $0.name.text == "override" }),
        let binding = variable.bindings.first,
        let identifier = binding.pattern.as(IdentifierPatternSyntax.self),
        identifier.identifier.text == propertyName,
        let accessorBlock = binding.accessorBlock,
        case .getter(let body) = accessorBlock.accessors,
        let literal = body.first?.item.as(StringLiteralExprSyntax.self)
      else {
        continue
      }

      return literal.representedLiteralValue
    }

    return nil
  }
}
