#if Macros
    @attached(peer)
    public macro Absent<Value>(_ value: Value) =
        #externalMacro(
            module: "Coder_Macros_Implementation",
            type: "Absent"
        )

    @attached(peer)
    public macro Named(_ key: String, number: Int64? = nil) =
        #externalMacro(
            module: "Coder_Macros_Implementation",
            type: "Named"
        )
#endif
