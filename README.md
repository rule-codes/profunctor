# profunctor

Use this package when a generic struct consumes its first type parameter and produces its second (a function wrapper, a parser, a handler) and you want to adapt both ends at once: attach @Profunctor and the struct gains a derived dimap.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/profunctor", branch: "main")`
- `.product(name: "Profunctor", package: "profunctor")`

## Products

- `Profunctor` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Profunctor

- `Profunctor()` (macro)

### Profunctor_Macro

- `Derivation` (enum)
- `Macro` (struct)
