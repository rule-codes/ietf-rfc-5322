import IETF_RFC_1123
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Mailbox Tests` {

    @Test(.tags(.`section 3.4.1`, .`rule addr-spec`))
    func `a mailbox reads a bare address`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("user@example.com")
        #expect(mailbox.localPart.description == "user")
        #expect(mailbox.domain.name == "example.com")
        #expect(mailbox.displayName == nil)
    }

    @Test
    func `a mailbox reads a display name with an angle-addr`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("John Doe <john@example.com>")
        #expect(mailbox.displayName == "John Doe")
        #expect(mailbox.localPart.description == "john")
        #expect(mailbox.domain.name == "example.com")
        #expect(mailbox.address == "john@example.com")
    }

    @Test
    func `a mailbox reads a quoted display name`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("\"Doe, John\" <john@example.com>")
        #expect(mailbox.displayName == "Doe, John")
        #expect(mailbox.address == "john@example.com")
    }

    @Test
    func `a mailbox builds from its local part and domain`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            localPart: .init("user"),
            domain: .init("example.com")
        )
        #expect(mailbox.displayName == nil)
        #expect(mailbox.localPart.description == "user")
        #expect(mailbox.domain.name == "example.com")
    }

    @Test
    func `a mailbox builds with a display name`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "Jane Smith",
            localPart: .init("jane"),
            domain: .init("example.com")
        )
        #expect(mailbox.displayName == "Jane Smith")
        #expect(mailbox.localPart.description == "jane")
        #expect(mailbox.domain.name == "example.com")
    }

    @Test
    func `a mailbox trims the whitespace around a display name`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "  Jane Smith  ",
            localPart: .init("jane"),
            domain: .init("example.com")
        )
        #expect(mailbox.displayName == "Jane Smith")
    }

    @Test
    func `every atext special character is accepted in the local part`() throws {
        for character in "!#$%&'*+-/=?^_`{|}~" {
            let mailbox = try IETF.RFC.`5322`.Mailbox("test\(character)user@example.com")
            #expect(mailbox.localPart.description.contains(character))
        }
    }

    @Test(.tags(.`rule local-part`))
    func `the whole atext alphabet fits in one local part`() throws {
        let localPart = "test!#$%&'*+-/=?^_`{|}~user"
        let mailbox = try IETF.RFC.`5322`.Mailbox("\(localPart)@example.com")
        #expect(mailbox.localPart.description == localPart)
    }

    @Test(arguments: [
        "user!tag@example.com",
        "user|tag@example.com",
        "test#value@example.com",
        "name+tag@example.com",
        "user=value@example.com",
        "test!user|tag@example.com",
    ])
    func `an address with atext specials round-trips through its text form`(
        _ address: String
    ) throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(address)
        #expect(mailbox.address == address)
        #expect(mailbox.description == address)
    }

    @Test
    func `a mailbox without a display name renders as its address`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("user@example.com")
        #expect(mailbox.description == "user@example.com")
    }

    @Test(.tags(.`section 3.4`, .`rule address`, .`rule mailbox`, .`rule name-addr`, .`rule angle-addr`, .`rule display-name`, .`rule mailbox-list`, .`rule address-list`))
    func `a mailbox with a display name renders as name-addr`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "John Doe",
            localPart: .init("john"),
            domain: .init("example.com")
        )
        #expect(mailbox.description == "John Doe <john@example.com>")
    }

    @Test
    func `a display name with specials renders quoted`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "Doe, John",
            localPart: .init("john"),
            domain: .init("example.com")
        )
        #expect(mailbox.description == "\"Doe, John\" <john@example.com>")
    }

    @Test
    func `the address leaves the display name out`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "John Doe",
            localPart: .init("john"),
            domain: .init("example.com")
        )
        #expect(mailbox.address == "john@example.com")
    }

    @Test
    func `a mailbox round-trips through its text form`() throws {
        let text = "\"Doe, John\" <john@example.com>"
        let mailbox = try IETF.RFC.`5322`.Mailbox(text)
        #expect(mailbox.description == text)
    }

    @Test(.tags(.`section 3.4.1`, .`rule addr-spec`))
    func `text without an at sign is rejected`() {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.missingAtSign) {
            _ = try IETF.RFC.`5322`.Mailbox("userexample.com")
        }
    }

    @Test
    func `consecutive dots in the local part are rejected`() {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
            _ = try IETF.RFC.`5322`.Mailbox("user..name@example.com")
        }
    }

    @Test
    func `a leading dot in the local part is rejected`() {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
            _ = try IETF.RFC.`5322`.Mailbox(".user@example.com")
        }
    }

    @Test
    func `a trailing dot in the local part is rejected`() {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
            _ = try IETF.RFC.`5322`.Mailbox("user.@example.com")
        }
    }

    @Test
    func `a local part longer than 64 octets is read`() throws {
        let localPart = String(repeating: "a", count: 65)
        #expect(try IETF.RFC.`5322`.Mailbox("\(localPart)@example.com").localPart.value == localPart)
    }

    @Test
    func `a quoted name holding an angle address is not read as the address`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("\"x <y@z.com>\" <a@b.com>")

        #expect(mailbox.address == "a@b.com")
        #expect(mailbox.displayName == "x <y@z.com>")
    }

    @Test
    func `a mailbox builds from an RFC 1123 domain`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "Jane Smith",
            localPart: .init("jane"),
            domain: IETF.RFC.`1123`.Domain("example.com")
        )
        #expect(mailbox.description == "Jane Smith <jane@example.com>")
    }

    static let faults: [(String, IETF.RFC.`5322`.Mailbox.Error)] = [
        ("é@x.test", .localPart(.nonASCIICharacters)),
        ("<a@b.example x", .invalidSyntax("x")),
        ("<a@b.example> x", .invalidSyntax("<a@b.example> x")),
        ("<.>", .missingAtSign),
        ("a@[x", .domain(.invalid("[x"))),
        ("a@", .domain(.invalid(""))),
        ("a b@x.test", .localPart(.invalidDotAtom)),
        ("<@a.example,@:c@d.example>", .localPart(.invalidDotAtom)),
        ("<@a.example c@d.example>", .localPart(.invalidDotAtom)),
        ("<@:c@d.example>", .localPart(.invalidDotAtom)),
        ("<,c@d.example>", .localPart(.invalidDotAtom)),
        ("<@a.example,@\"c\"@d.example>", .localPart(.invalidDotAtom)),
    ]

    @Test(arguments: faults)
    func `text that is no mailbox is refused with its fault`(
        _ text: String,
        _ error: IETF.RFC.`5322`.Mailbox.Error
    ) {
        #expect(throws: error) { try IETF.RFC.`5322`.Mailbox(text) }
        #expect(IETF.RFC.`5322`.Mailbox(rawValue: text) == nil)
    }

    @Test
    func `an obsolete domain literal is not generable in a mailbox`() throws {
        #expect(try !IETF.RFC.`5322`.Mailbox("a@[x\u{1}]").isGenerable)
        #expect(try !IETF.RFC.`5322`.Mailbox("\"a\u{1}\" <a@x.test>").isGenerable)
        #expect(try IETF.RFC.`5322`.Mailbox("A <a@x.test>").isGenerable)
    }

    @Test
    func `the raw value of a mailbox is its text form`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("A <a@x.test>")
        #expect(mailbox.rawValue == "A <a@x.test>")
        #expect(IETF.RFC.`5322`.Mailbox(rawValue: "A <a@x.test>") == mailbox)
    }
}
