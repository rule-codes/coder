#if Macros
    import SwiftDiagnostics

    extension Coded {
        struct Message {
            let text: String
        }
    }

    extension Coded.Message: DiagnosticMessage {
        var message: String { text }
        var diagnosticID: MessageID { MessageID(domain: "Coder", id: "Coded") }
        var severity: DiagnosticSeverity { .error }
    }
#endif
