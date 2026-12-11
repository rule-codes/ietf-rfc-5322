extension IETF.RFC.`5322`.Mailbox.LocalPart {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {
        case nonASCIICharacters
        case tooLong(_ length: Int)
        case invalidQuotedString
        case invalidDotAtom
        case consecutiveDots
        case leadingOrTrailingDot
    }
}
