extension IETF.RFC.`5322`.Mailbox.LocalPart {

    @frozen public enum Error: Swift::Error, Equatable {
        case nonASCIICharacters
        case invalidQuotedString
        case invalidDotAtom
        case consecutiveDots
        case leadingOrTrailingDot
    }
}

extension IETF.RFC.`5322`.Mailbox.LocalPart.Error: Swift.Hashable {}
