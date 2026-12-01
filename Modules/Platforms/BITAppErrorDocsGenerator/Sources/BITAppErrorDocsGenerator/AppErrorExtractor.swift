import Foundation
import RegexBuilder
import SwiftSyntax

// MARK: - AppErrorExtractor

struct AppErrorExtractor {

  // MARK: Internal

  static func extract(typeName: String, members: MemberBlockItemListSyntax) -> [AppErrorEntry] {
    var codes = extractRawValueCodes(from: members)

    let codeMappings = extractComputedPropertyMappings(from: members, propertyName: "code")
    for (key, value) in codeMappings {
      codes[key] = value
    }

    let descriptions = extractComputedPropertyMappings(from: members, propertyName: "failureReason")

    return codes.compactMap { caseName, code in
      guard let description = descriptions[caseName] else {
        return nil
      }

      return AppErrorEntry(code: code, description: description, type: typeName)
    }
  }

  // MARK: Private

  private static func extractRawValueCodes(from members: MemberBlockItemListSyntax) -> [String: String] {
    var result = [String: String]()
    for member in members {
      guard let enumCase = member.decl.as(EnumCaseDeclSyntax.self) else { continue }
      for element in enumCase.elements {
        guard let rawValue = element.rawValue?.value.as(StringLiteralExprSyntax.self) else {
          continue
        }
        result[element.name.text] = rawValue.text
      }
    }

    return result
  }

  private static func extractComputedPropertyMappings(from members: MemberBlockItemListSyntax, propertyName: String) -> [String: String] {
    let variable = members
      .compactMap { $0.decl.as(VariableDeclSyntax.self) }
      .first {
        guard
          let binding = $0.bindings.first,
          let identifier = binding.pattern.as(IdentifierPatternSyntax.self)
        else { return false }
        return identifier.identifier.text == propertyName
      }
    guard let variable else { return [:] }

    return extractMappings(from: variable)
  }

  private static func extractMappings(from variable: VariableDeclSyntax) -> [String: String] {
    var result = [String: String]()
    guard let codeBlock = variable.getterCodeBlock else { return [:] }
    for item in codeBlock {
      guard let cases = item.switchCases else { continue }
      for switchCase in cases {
        guard
          let switchCase = switchCase.as(SwitchCaseSyntax.self),
          let caseName = switchCase.caseName
        else {
          continue
        }
        result[caseName] = switchCase.caseValue
      }
    }

    return result
  }
}

extension VariableDeclSyntax {
  fileprivate var getterCodeBlock: CodeBlockItemListSyntax? {
    guard
      let binding = bindings.first,
      let accessorBlock = binding.accessorBlock
    else {
      return nil
    }
    guard case .getter(let codeBlock) = accessorBlock.accessors else {
      return nil
    }
    return codeBlock
  }
}

extension CodeBlockItemSyntax {
  fileprivate var switchCases: SwitchCaseListSyntax? {
    guard
      let expressionStmt = item.as(ExpressionStmtSyntax.self),
      let switchExpr = expressionStmt.expression.as(SwitchExprSyntax.self)
    else {
      return nil
    }
    return switchExpr.cases
  }
}

extension SwitchCaseSyntax {
  fileprivate var caseName: String? {
    guard
      case .case(let caseLabel) = label,
      let caseItem = caseLabel.caseItems.first,
      let pattern = caseItem.pattern.as(ExpressionPatternSyntax.self)
    else {
      return nil
    }

    if let memberAccess = pattern.expression.as(MemberAccessExprSyntax.self) {
      return memberAccess.declName.baseName.text // case .foo
    }

    if
      let functionCall = pattern.expression.as(FunctionCallExprSyntax.self),
      let memberAccess = functionCall.calledExpression.as(MemberAccessExprSyntax.self)
    {
      return memberAccess.declName.baseName.text // case .foo(String)
    }

    return nil
  }

  fileprivate var caseValue: String? {
    guard
      let statement = statements.first,
      let stringLiteral = statement.item.as(StringLiteralExprSyntax.self)
    else {
      return nil
    }
    return stringLiteral.text
  }
}

extension StringLiteralExprSyntax {
  fileprivate var text: String {
    segments.compactMap {
      if let segment = $0.as(StringSegmentSyntax.self) {
        return segment.content.text
      }
      if let segment = $0.as(ExpressionSegmentSyntax.self) {
        return "<\(segment.expressions.description)>"
      }
      return nil
    }.joined()
  }
}
