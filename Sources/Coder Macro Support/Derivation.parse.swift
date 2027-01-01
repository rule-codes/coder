#if Syntax || Macros
    extension Derivation {
        public static func parse(cases: [(name: String, key: String, payload: Derivation)], format: String, output: String) -> String {
            let bare = cases.filter(\.payload.parts.isEmpty)
            let valued = cases.filter { !$0.payload.parts.isEmpty }
            let names = bare.map { "if \(format).matches(name, .init(\($0.key))) { return \($0.payload.construct) }" }
            let named = """
                if let name = try \(format).name(&input) {
                    \((names + ["throw \(format).unknown(\"\\(name)\", at: input)"]).joined(separator: "\n    "))
                }
                """
            guard !valued.isEmpty else { return "\(named)\nthrow \(format).unknown(\"no case\", at: input)" }
            let readers = valued.enumerated().map { index, one in
                """
                func case\(index)(_ input: inout \(format).Input) throws(\(format).Failure) -> \(output) {
                    \(one.payload.parse.replacing("\n", with: "\n    "))
                }
                """
            }
            let choices = valued.enumerated().map { index, one in
                """
                if \(format).matches(key, .init(\(one.key))) {
                    let value: \(output)
                    do throws(\(format).Failure) { value = try case\(index)(&input) } catch { throw \(format).failure(error, under: .init(\(one.key)), at: input) }
                    guard try \(format).key(&reading, from: &input) == nil else { throw \(format).unknown("a second case", at: input) }
                    return value
                }
                """
            }
            return """
                \((readers + (bare.isEmpty ? [] : [named])).joined(separator: "\n"))
                var reading: \(format).Reading = try \(format).reading(&input)
                guard let key = try \(format).key(&reading, from: &input) else { throw \(format).unknown("no case", at: input) }
                \(choices.joined(separator: "\n"))
                throw \(format).unknown("\\(key)", at: input)
                """
        }

        public static func serialize(cases: [(name: String, key: String, payload: Derivation)], format: String) -> String {
            let choices = cases.map { one in
                guard !one.payload.parts.isEmpty else { return "case .`\(one.name)`:\n    try \(format).write(.init(\(one.key)), into: &buffer)" }
                return """
                    case .`\(one.name)`(\(one.payload.parts.map { "let \($0.value)" }.joined(separator: ", "))):
                        var outer: \(format).Writing = try \(format).writing(count: .init(1 as Swift.UInt), into: &buffer)
                        try \(format).write(.init(\(one.key)), &outer, into: &buffer)
                        do throws(\(format).Failure) {
                            \(one.payload.serialize.replacing("\n", with: "\n        "))
                        } catch {
                            throw \(format).failure(error, under: .init(\(one.key)))
                        }
                        try \(format).end(outer, into: &buffer)
                    """
            }
            return """
                switch copy output {
                \(choices.joined(separator: "\n"))
                }
                """
        }

        static func parse(raw coder: String, format: String, output: String) -> String {
            """
            let raw = try \(coder).parse(&input)
            guard let value = \(output)(rawValue: raw) else { throw \(format).unknown("\\(raw)", at: input) }
            return value
            """
        }

        static func serialize(raw coder: String) -> String { "try \(coder).serialize((copy output).rawValue, into: &buffer)" }
    }
#endif
