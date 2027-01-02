#if Macros
    public import Coder

    @attached(member, names: named(parse), named(serialize))
    public macro Coded<each Format: Coder.Format>(_ formats: repeat (each Format).Type, keys: Coder.Keys = .declared, nulls: Coder.Nulls = .written) =
        #externalMacro(
            module: "Coder_Macros_Implementation",
            type: "Coded"
        )
#endif
