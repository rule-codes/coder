import Coder
import Skip

typealias Invalid = Skip<Int, String>.Coder<
    Coder.Witness<Substring, Int, String, Never>,
    Coder.Witness<Substring, String, String, Never>, Never
>
