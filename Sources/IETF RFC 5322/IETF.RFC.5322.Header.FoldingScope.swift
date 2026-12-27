extension IETF.RFC.`5322`.Header {

    struct FoldingScope {
        private var isQuoted = false
        private var isLiteral = false
        private var isEscaped = false
        private var commentDepth = 0
    }
}

extension IETF.RFC.`5322`.Header.FoldingScope {

    var isOutside: Bool { !isQuoted && !isLiteral && commentDepth == 0 }

    mutating func take(_ code: UInt8) {
        if isEscaped {
            isEscaped = false
            return
        }
        switch code {
        case 0x5C: isEscaped = isQuoted || isLiteral || commentDepth > 0
        case 0x22 where !isLiteral && commentDepth == 0: isQuoted = !isQuoted
        case 0x28 where !isQuoted && !isLiteral: commentDepth += 1
        case 0x29 where !isQuoted && !isLiteral && commentDepth > 0: commentDepth -= 1
        case 0x5B where isOutside: isLiteral = true
        case 0x5D: isLiteral = false
        default: break
        }
    }
}
