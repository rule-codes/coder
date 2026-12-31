#if Macros
    public import Coder

    @attached(member, names: named(parse), named(serialize))
    public macro Coded(_ formats: any Coder.Format.Type..., keys: Coder.Keys = .declared, nulls: Coder.Nulls = .written) =
        #externalMacro(
            module: "Coder_Macros_Implementation",
            type: "Coded"
        )
#endif
