`@Coded(X.Format.self)`, of the product `Coder Format Macros`, writes the reading and writing of a struct or an enum in each format it names. A format is a type that conforms to `Coder.Format`; `Tests/Coder Format Macros Tests/Notation.swift` has one in full.

An enum is written as its raw value, when it has one. Else a case without values is its name, and a case with values is a record of one member: the name of the case, with the values under their labels, or `_0`, `_1` by place where they have none.
