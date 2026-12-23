import Profunctor
import Testing

@Profunctor
private struct Function<Input, Output> {
    var call: (Input) -> Output
}

@Profunctor
private struct call<Input, Output> {
    var call: (Input) -> Output
}

@Test
func `derived dimap builds a struct named like its stored property`() {
    let length = call<String, Int> { $0.count }.dimap({ (number: Int) in String(number) }, { $0 * 2 })

    #expect(length.call(123) == 6)
}

@Test
func `derived dimap transforms both sides`() {
    let length = Function<String, Int> { $0.count }
    let described = length.dimap(
        { (characters: [Character]) in String(characters) },
        { "length=\($0)" }
    )

    #expect(described.call(["B", "l", "o", "b"]) == "length=4")
}
