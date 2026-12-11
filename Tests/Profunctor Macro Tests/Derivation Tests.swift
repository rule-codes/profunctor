import Profunctor_Macro
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

enum `Derivation Tests` {}

extension `Derivation Tests` {
    static func expansion(_ source: DeclSyntax) -> String {
        guard let declaration = source.as(StructDeclSyntax.self) else { return "" }
        return Derivation.expansion(of: declaration).map(\.description).joined(separator: "\n")
    }

    static func fails(_ source: DeclSyntax) -> Bool {
        expansion(source).hasPrefix("#error(\"@Profunctor ")
    }
}

extension `Derivation Tests` {
    @Suite struct `The input is contravariant and the output covariant, by position` {
        @Test func `Parameters in their own positions derive dimap`() {
            let derived = `Derivation Tests`.expansion("struct S<Output, Input> { let f: (Output) -> Input }")
            #expect(derived.contains("func dimap"))
        }

        @Test func `A parameter in the wrong position fails expansion`() {
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: (O) -> I }"))
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: I }"))
        }
    }

    @Suite struct `The derivation sees through functions, tuples, arrays and optionals only` {
        @Test func `Nested functions, tuples, arrays and optionals derive dimap`() {
            let derived = `Derivation Tests`.expansion("struct S<I, O> { let f: [((I) -> O?, Int)]?; let g: ((O) -> I) -> O }")
            #expect(derived.contains("func dimap"))
        }

        @Test func `Another type constructor, an effect or an ownership modifier fails expansion`() {
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: Set<O> }"))
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: (I) async -> O }"))
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: (I) throws -> O }"))
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: (borrowing I) -> O }"))
            #expect(`Derivation Tests`.fails("struct S<I, O> { let f: (inout I) -> O }"))
        }
    }

    @Suite struct `The struct has exactly two unconstrained parameters and a memberwise initializer` {
        @Test func `Another count of parameters, or a constrained one, fails expansion`() {
            #expect(`Derivation Tests`.fails("struct S<I> { let f: (I) -> I }"))
            #expect(`Derivation Tests`.fails("struct S<I, O, P> { let f: (I) -> O }"))
            #expect(`Derivation Tests`.fails("struct S<I: Equatable, O> { let f: (I) -> O }"))
            #expect(`Derivation Tests`.fails("struct S<I, O> where I: Equatable { let f: (I) -> O }"))
        }

        @Test func `dimap rebuilds the struct through its memberwise initializer`() {
            let derived = `Derivation Tests`.expansion("struct S<I, O> { let f: (I) -> O; var g: [O] }")
            #expect(derived.contains("S<MappedInput, MappedOutput>(f: "))
            #expect(derived.contains(", g: "))
        }
    }

    @Suite struct `Failures surface at compile time` {
        @Test func `A derivation failure on a struct is an error prefixed with the macro's name`() {
            #expect(`Derivation Tests`.expansion("struct S<I, O> { let f: (O) -> I }").hasPrefix("#error(\"@Profunctor "))
        }

        @Test func `The macro on anything but a struct throws at expansion`() {
            let enumeration: DeclSyntax = "enum E<I, O> { case f((I) -> O) }"
            let attribute: AttributeSyntax = "@Profunctor"
            #expect(throws: SwiftSyntaxMacros.MacroExpansionErrorMessage.self) {
                _ = try Macro.expansion(
                    of: attribute,
                    providingMembersOf: enumeration.as(EnumDeclSyntax.self)!,
                    conformingTo: [],
                    in: BasicMacroExpansionContext()
                )
            }
        }
    }

    @Suite struct `dimap has the access of its struct` {
        @Test func `A public or package struct gets a dimap of the same access, and any other the default`() {
            #expect(`Derivation Tests`.expansion("public struct S<I, O> { let f: (I) -> O }").hasPrefix("public func dimap"))
            #expect(`Derivation Tests`.expansion("package struct S<I, O> { let f: (I) -> O }").hasPrefix("package func dimap"))
            #expect(`Derivation Tests`.expansion("struct S<I, O> { let f: (I) -> O }").hasPrefix("func dimap"))
            #expect(`Derivation Tests`.expansion("private struct S<I, O> { let f: (I) -> O }").hasPrefix("func dimap"))
        }
    }
}
