#if Syntax || Macros
    extension String {
        public var snake: String {
            let characters = Array(self)
            var key = ""
            for (index, character) in characters.enumerated() {
                if character.isUppercase, index > 0 {
                    let previous = characters[index - 1]
                    let next = index + 1 < characters.count ? characters[index + 1] : nil
                    let after = index + 2 < characters.count ? characters[index + 2] : nil
                    let plural =
                        next == "s"
                        && (after == nil
                            || (after?.isLowercase == false
                                && !(after?.isUppercase == true && (character == "I" || character == "A"))))
                    if previous.isLowercase || previous.isNumber || (previous.isUppercase && next?.isLowercase == true && !plural) {
                        key.append("_")
                    }
                }
                key.append(contentsOf: character.lowercased())
            }
            return key
        }
    }
#endif
