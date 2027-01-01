# coder

Use this package when one grammar must both parse a value from input and print it back into a buffer, so the two directions cannot drift apart.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/coder", branch: "main")`
- `.product(name: "Coder", package: "coder")`
- `.product(name: "Coder Macros", package: "coder")`, which needs `traits: ["Macros"]` on the `.package` line
- `.product(name: "Coder Macro Support", package: "coder")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Start

`@Coded(X.Format.self)`, of the product `Coder Format Macros`, writes the reading and writing of a struct or an enum in each format it names. A format is a type that conforms to `Coder.Format`; `Tests/Coder Format Macros Tests/Notation.swift` has one in full.

An enum is written as its raw value, when it has one. Else a case without values is its name, and a case with values is a record of one member: the name of the case, with the values under their labels, or `_0`, `_1` by place where they have none.

## Products

- `Coder` (library)
- `Coder Macros` (library)
- `Coder Macro Support` (library)

## Traits

- `Choice`
- `Always`
- `Either`
- `Pair`
- `Skip`
- `Map`
- `Optic`
- `Repetition`
- `Predicate`
- `Checkpoint`
- `Byte`
- `Carrier`
- `Operation`
- `Macros`
- `Syntax`
- `IteratorLeaves`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Coder

- `Always.Coder` (struct)
- `Always.Coder.Failure` (typealias)
- `Always.Coder.Output` (typealias)
- `Array.Coder` (struct)
- `Array.Coder.Buffer` (typealias)
- `Array.Coder.Error` (enum)
- `Array.Coder.Failure` (typealias)
- `Array.Coder.Input` (typealias)
- `Array.Coder.Output` (typealias)
- `Byte.Coding` (typealias)
- `Cardinal.Coder` (struct)
- `Cardinal.Coder.Buffer` (typealias)
- `Cardinal.Coder.Error` (enum)
- `Cardinal.Coder.Failure` (typealias)
- `Cardinal.Coder.Input` (typealias)
- `Cardinal.Coder.Output` (typealias)
- `Coder` (enum)
- `Coder.Builder` (struct)
- `Coder.Choice` (enum)
- `Coder.Choice.Balanced` (enum)
- `Coder.Choice.Balanced.Building` (protocol)
- `Coder.Choice.Balanced.Full` (struct)
- `Coder.Choice.Balanced.Leaf` (struct)
- `Coder.Choice.Balanced.Pair` (struct)
- `Coder.Choice.Balanced.Protocol` (protocol)
- `Coder.Choice.Balanced.Top` (struct)
- `Coder.Choice.Balanced.Vacant` (struct)
- `Coder.Choice.Builder` (struct)
- `Coder.Choice.Optional` (struct)
- `Coder.Choice.Optional.Buffer` (typealias)
- `Coder.Choice.Optional.Failure` (typealias)
- `Coder.Choice.Optional.Input` (typealias)
- `Coder.Choice.Optional.Output` (typealias)
- `Coder.Choice.Sequence` (struct)
- `Coder.Choice.Two` (struct)
- `Coder.Choice.Two.Buffer` (typealias)
- `Coder.Choice.Two.Failure` (typealias)
- `Coder.Choice.Two.Input` (typealias)
- `Coder.Choice.Two.Output` (typealias)
- `Coder.First` (enum)
- `Coder.First.Element` (struct)
- `Coder.First.Element.Buffer` (typealias)
- `Coder.First.Element.Failure` (typealias)
- `Coder.First.Element.Output` (typealias)
- `Coder.First.Literal` (struct)
- `Coder.First.Literal.Buffer` (typealias)
- `Coder.First.Literal.Failure` (typealias)
- `Coder.First.Literal.Output` (typealias)
- `Coder.First.Where` (struct)
- `Coder.First.Where.Failure` (typealias)
- `Coder.First.Where.Output` (typealias)
- `Coder.Keys` (enum)
- `Coder.Nulls` (enum)
- `Coder.Text` (struct)
- `Coder.Trail` (struct)
- `Coder.Witness` (struct)
- `Coding` (protocol)
- `Either.Coder` (struct)
- `Either.Coder.Buffer` (typealias)
- `Either.Coder.Failure` (typealias)
- `Either.Coder.Input` (typealias)
- `Either.Coder.Output` (typealias)
- `Map.Coder` (struct)
- `Map.Coder.Buffer` (typealias)
- `Map.Coder.Failure` (typealias)
- `Map.Coder.Input` (typealias)
- `Map.Coder.Output` (typealias)
- `Map.Error.Coder` (struct)
- `Map.Error.Coder.Buffer` (typealias)
- `Map.Error.Coder.Failure` (typealias)
- `Map.Error.Coder.Input` (typealias)
- `Map.Error.Coder.Output` (typealias)
- `Optic.Adapter.Coder` (struct)
- `Optic.Adapter.Coder.Buffer` (typealias)
- `Optic.Adapter.Coder.Failure` (typealias)
- `Optic.Adapter.Coder.Input` (typealias)
- `Optic.Adapter.Coder.Output` (typealias)
- `Optic.Case.Coder` (struct)
- `Optic.Case.Coder.Buffer` (typealias)
- `Optic.Case.Coder.Failure` (typealias)
- `Optic.Case.Coder.Output` (typealias)
- `Optic.Isomorphism.Coder` (struct)
- `Optic.Isomorphism.Coder.Buffer` (typealias)
- `Optic.Isomorphism.Coder.Failure` (typealias)
- `Optic.Isomorphism.Coder.Input` (typealias)
- `Optic.Isomorphism.Coder.Output` (typealias)
- `Optional.Coder` (struct)
- `Optional.Coder.Buffer` (typealias)
- `Optional.Coder.Error` (enum)
- `Optional.Coder.Failure` (typealias)
- `Optional.Coder.Input` (typealias)
- `Optional.Coder.Output` (typealias)
- `Optional.Coder.Prefixed` (struct)
- `Optional.Coder.Prefixed.Buffer` (typealias)
- `Optional.Coder.Prefixed.Error` (enum)
- `Optional.Coder.Prefixed.Failure` (typealias)
- `Optional.Coder.Prefixed.Input` (typealias)
- `Optional.Coder.Prefixed.Output` (typealias)
- `Pair.Coder` (struct)
- `Pair.Coder.Buffer` (typealias)
- `Pair.Coder.Input` (typealias)
- `Pair.Coder.Output` (typealias)
- `Predicate.Coder` (struct)
- `Predicate.Coder.Buffer` (typealias)
- `Predicate.Coder.Failure` (typealias)
- `Predicate.Coder.Input` (typealias)
- `Predicate.Coder.Output` (typealias)
- `Repetition.Coder` (struct)
- `Repetition.Coder.Buffer` (typealias)
- `Repetition.Coder.Failure` (typealias)
- `Repetition.Coder.Input` (typealias)
- `Repetition.Coder.Output` (typealias)
- `Skip.Coder` (struct)
- `Skip.Coder.Buffer` (typealias)
- `Skip.Coder.Input` (typealias)
- `Skip.Coder.Output` (typealias)
- `String.Coder` (struct)
- `String.Coder.Buffer` (typealias)
- `String.Coder.Error` (enum)
- `String.Coder.Lossless` (struct)
- `String.Coder.Lossless.Buffer` (typealias)
- `String.Coder.Prefixed` (struct)
- `String.Coder.Prefixed.Buffer` (typealias)
- `String.Coder.Prefixed.Error` (enum)
- `String.Coder.Prefixed.Failure` (typealias)
- `String.Coder.Prefixed.Input` (typealias)
- `String.Coder.Prefixed.Output` (typealias)

### Coder_Macros

- `Absent(_:)` (macro)
- `Named(_:)` (macro)

### Coder_Macros_Implementation

- `Absent` (enum)
- `Named` (enum)
