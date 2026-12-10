@attached(peer)
public macro Absent<Value>(_ value: Value) =
    #externalMacro(
        module: "Coder_Macros_Implementation",
        type: "AbsentMacro"
    )

@attached(peer)
public macro Named(_ key: String) =
    #externalMacro(
        module: "Coder_Macros_Implementation",
        type: "NamedMacro"
    )
