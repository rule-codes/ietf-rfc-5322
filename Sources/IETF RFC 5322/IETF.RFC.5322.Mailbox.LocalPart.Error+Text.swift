extension IETF.RFC.`5322`.Mailbox.LocalPart.Error: TextOutputStreamable {

    public func write<Target: TextOutputStream>(to target: inout Target) {
        switch self {
        case .nonASCIICharacters:
            target.write("Local part contains non-ASCII characters")

        case .invalidQuotedString:
            target.write("Invalid quoted string")

        case .invalidDotAtom:
            target.write("Invalid dot-atom")

        case .consecutiveDots:
            target.write("Consecutive dots")

        case .leadingOrTrailingDot:
            target.write("Leading or trailing dot")
        }
    }
}
