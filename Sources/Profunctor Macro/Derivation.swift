public import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import Type_Algebra_Syntax

public enum Derivation {}

extension Derivation {
    public static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do throws(MacroExpansionErrorMessage) {
            return try members(of: declaration)
        } catch {
            return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: error.message)))")]
        }
    }

    private static func members(
        of declaration: some DeclGroupSyntax
    ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
        do {
            return try Type.Syntax.Mapping.members(
                of: declaration,
                method: "dimap",
                parameters: [.init("MappedInput", backward: "input"), .init("MappedOutput", forward: "output")]
            )
        } catch {
            throw MacroExpansionErrorMessage("@Profunctor " + String(describing: error))
        }
    }
}
