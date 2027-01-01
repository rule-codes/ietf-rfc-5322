import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Mailbox.LocalPart Tests` {

    static let faults: [(String, IETF.RFC.`5322`.Mailbox.LocalPart.Error)] = [
        ("é", .nonASCIICharacters), ("a b", .invalidDotAtom), ("", .invalidDotAtom), ("(a", .invalidDotAtom),
        ("\"a", .invalidQuotedString), ("\"a\" b", .invalidQuotedString), (".a", .leadingOrTrailingDot),
        ("a.", .leadingOrTrailingDot), ("a..b", .consecutiveDots), ("a.b c", .invalidDotAtom),
        ("a@..", .invalidDotAtom),
    ]

    @Test(.tags(.`rule local-part`), arguments: faults)
    func `text that is no local part is refused with its fault`(
        _ text: String,
        _ error: IETF.RFC.`5322`.Mailbox.LocalPart.Error
    ) {
        #expect(throws: error) { try IETF.RFC.`5322`.Mailbox.LocalPart(text) }
    }
}
