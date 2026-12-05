import Coder
import Skip

typealias Invalid = Skip<Int, String>.Coder<
    Coder<Substring, Int, String, Never>,
    Coder<Substring, String, String, Never>, Never
>
