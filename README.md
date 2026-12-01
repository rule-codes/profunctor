# profunctor

Use this package when a generic struct consumes its first type parameter and produces its second (a function wrapper, a parser, a handler) and you want to adapt both ends at once: attach `@Profunctor` and the struct gains a derived `dimap`. When the struct has one parameter that only flows out, use swift-functor; one that only flows in, swift-contravariant; two that both flow out, swift-bifunctor.

## Laws

- The first generic parameter is the input and the second is the output, by position, not by name. In every stored property the input may appear only in contravariant position (a function argument) and the output only in covariant position; a parameter in the wrong position fails expansion.
- The derivation sees through non-async, non-throwing functions, tuples, arrays and optionals, nested to any depth. Any other type constructor, an effectful function or an ownership modifier mentioning a parameter fails expansion.
- The struct must declare exactly two unconstrained generic parameters, and `dimap` rebuilds it through its memberwise initializer, so every stored property must be settable there.
- Derivation failures on a struct surface as a compile-time `#error` prefixed `@Profunctor`, not as a runtime failure. Attaching `@Profunctor` to anything other than a struct is a macro diagnostic thrown at expansion.
- `dimap` is `public` or `package` when the struct is, and has default access otherwise.
- `dimap` satisfies the profunctor laws: mapping with two identities is the identity, and two successive `dimap`s equal one `dimap` with the input functions composed in reverse order and the output functions composed in order.
