#if Syntax
    extension String {
        public var snake: String {
            let characters = Array(self)
            var key = ""
            for (index, character) in characters.enumerated() {
                if character.isUppercase, index > 0 {
                    let previous = characters[index - 1]
                    let next = index + 1 < characters.count ? characters[index + 1] : nil
                    if previous.isLowercase || previous.isNumber || (previous.isUppercase && next?.isLowercase == true) {
                        key.append("_")
                    }
                }
                key.append(contentsOf: character.lowercased())
            }
            return key
        }
    }
#endif
