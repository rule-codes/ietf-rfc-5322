import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Mailbox.Error+Text Tests` {

    static let texts: [(IETF.RFC.`5322`.Mailbox.Error, String)] = [
        (.missingAtSign, "Missing @ sign"),
        (.localPart(.nonASCIICharacters), "Invalid local part: Local part contains non-ASCII characters"),
        (.localPart(.invalidQuotedString), "Invalid local part: Invalid quoted string"),
        (.localPart(.invalidDotAtom), "Invalid local part: Invalid dot-atom"),
        (.localPart(.consecutiveDots), "Invalid local part: Consecutive dots"),
        (.localPart(.leadingOrTrailingDot), "Invalid local part: Leading or trailing dot"),
        (.domain(.invalid("x")), "Invalid domain: x"),
        (.domain(.token(.unterminatedComment)), "Invalid domain: malformed comment"),
        (.invalidDisplayName("x", reason: "y"), "Invalid display name 'x': y"),
        (.invalidSyntax("x"), "Not an address: x"),
        (.token(.unterminatedComment), "Malformed comment or quoted string"),
        (.notGenerable("x"), "Read in an obsolete form and not writable: x"),
    ]

    @Test(arguments: texts)
    func `an error states its fault`(_ error: IETF.RFC.`5322`.Mailbox.Error, _ text: String) {
        #expect(IETF.RFC.`5322`.Error.mailbox(error).description == "Email address error: " + text)
    }
}
