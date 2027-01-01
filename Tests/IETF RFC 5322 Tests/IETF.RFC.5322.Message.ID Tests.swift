import ASCII
import Byte
import IETF_RFC_1123
import IETF_RFC_5322
import Testing

#if Coder
    import Coder
    import Parser
#endif

@Suite
struct `IETF.RFC.5322.Message.ID Tests` {

    @Test(.tags(.`rule msg-id`, .`rule id-left`, .`rule id-right`, .`rule no-fold-literal`))
    func `an identifier has a left and a right side`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID(" (id) <5678.21-Nov-1997@example.com> (end)")
        #expect(identifier.idLeft == "5678.21-Nov-1997")
        #expect(identifier.idRight == "example.com")
        #expect(identifier.description == "<5678.21-Nov-1997@example.com>")
        #expect(try IETF.RFC.`5322`.Message.ID("a@[192.0.2.1]").idRight == "[192.0.2.1]")
    }

    @Test(.tags(.`rule obs-id-left`, .`rule obs-id-right`))
    func `A.6.3 reads the obsolete identifier`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID("<1234   @   local(blah)  .machine .example>")
        #expect(identifier.description == "<1234@local.machine.example>")
        #expect(identifier.isGenerable)
    }

    @Test(
        .tags(.`rule msg-id`, .`rule id-left`, .`rule id-right`, .`rule no-fold-literal`),
        arguments: [
            "<a@b@c>", "<@>", "<a@>", "<@b>", "<..@..>", "<a(b@c>", "<a<b@c>", "a@b>", "<a@b", "<a@b> x",
        ]
    )
    func `text that is no identifier is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) { try IETF.RFC.`5322`.Message.ID(text) }
    }

    @Test(.tags(.`section 3.6.4`, .`rule message-id`, .`rule in-reply-to`, .`rule references`))
    func `a list reads one or more identifiers`() throws {
        let list = try IETF.RFC.`5322`.Message.ID.List("<a@x.test> <b@x.test>(c)\r\n <c@x.test><d@x.test>")
        #expect(list.ids.map(\.idLeft) == ["a", "b", "c", "d"])
        #expect(list.description == "<a@x.test> <b@x.test> <c@x.test> <d@x.test>")
        #expect(list.isGenerable)
    }

    @Test(.tags(.`section 4.5.4`, .`rule obs-message-id`, .`rule obs-in-reply-to`, .`rule obs-references`))
    func `the phrases of the obsolete form are ignored`() throws {
        let list = try IETF.RFC.`5322`.Message.ID.List(
            #"Your message of "Tue, 1 Jul" <a@x.test> from John Q. Doe <b@x.test>"#
        )
        #expect(list.ids.map(\.idLeft) == ["a", "b"])
        #expect(try IETF.RFC.`5322`.Message.ID.List("your letter").ids.isEmpty)
    }

    @Test
    func `a list with a broken identifier is refused`() {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
            try IETF.RFC.`5322`.Message.ID.List("<a@x.test> <b@@x.test>")
        }
    }

    @Test(.tags(.`rule obs-id-left`, .`rule obs-id-right`))
    func `an identifier with a quoted left side is read and not generated`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID(#"<"a b"@x.test>"#)
        #expect(identifier.idLeft == "a b")
        #expect(!identifier.isGenerable)
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "a b", domain: IETF.RFC.`5322`.Domain("x.test"))
        }
    }

    @Test
    func `an identifier builds from an RFC 1123 domain`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID(uniqueId: "a.b", domain: IETF.RFC.`1123`.Domain("x.test"))
        #expect(identifier.description == "<a.b@x.test>")
    }

    @Test(.tags(.`rule msg-id`, .`rule id-left`, .`rule id-right`, .`rule no-fold-literal`))
    func `an identifier with a domain literal can be generated`() throws {
        #expect(try IETF.RFC.`5322`.Message.ID("a@[192.0.2.1]").isGenerable)
    }

    #if Coder
        @Test
        func `the coder reads a bracketed identifier and leaves the rest`() throws {
            var input = [Byte](utf8: "<a@x.test> <b@x.test>")[...]
            let identifier = try IETF.RFC.`5322`.Message.ID.coder.parse(&input)
            #expect(identifier.idLeft == "a")
            #expect(input == [Byte](utf8: "<b@x.test>")[...])
        }
    #endif

    static let texts = [
        "é", "é<a@x.test>", "<é@x.test>", "<a@é.test>", "<a@x.é>", "é@x.test", "a@é.test", "<a@x.test> é",
        "<a@x.test>é",
    ]

    static let octets: [[Byte]] = [0x80, 0xFF].flatMap { (octet: UInt8) -> [[Byte]] in
        let byte = [Byte(bitPattern: octet)]
        return [
            byte,
            byte + [Byte](utf8: "<a@x.test>"),
            [Byte](utf8: "<") + byte + [Byte](utf8: "@x.test>"),
            [Byte](utf8: "<a@") + byte + [Byte](utf8: ".test>"),
            [Byte](utf8: "<a@x.") + byte + [Byte](utf8: ">"),
            [Byte](utf8: "<\"a>\"") + byte + [Byte](utf8: "@x.test>"),
            byte + [Byte](utf8: "@x.test"),
            [Byte](utf8: "a@") + byte,
            [Byte](utf8: "<a@x.test> ") + byte,
            [Byte](utf8: "<a@x.test> (") + byte + [Byte](utf8: ")"),
        ]
    }

    static func text(_ bytes: some Swift.Sequence<Byte>) -> String {
        String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
    }

    @Test(arguments: texts)
    func `an identifier from text that is not ASCII is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.nonASCII(text)) {
            try IETF.RFC.`5322`.Message.ID(text)
        }
    }

    @Test(arguments: octets)
    func `an identifier from octets that are not ASCII is refused`(_ bytes: [Byte]) {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.nonASCII(Self.text(bytes))) {
            try IETF.RFC.`5322`.Message.ID(ascii: bytes)
        }
    }

    @Test(arguments: octets)
    func `reading an identifier stops before an octet that is not ASCII or refuses it`(_ bytes: [Byte]) {
        var input = bytes[...]
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            _ = try IETF.RFC.`5322`.Message.ID.read(&input)
            #expect(input.contains { $0.bitPattern >= 0x80 })
        } catch {
            #expect(error == .nonASCII(Self.text(bytes)))
        }
    }

    @Test(arguments: texts)
    func `a list from text that is not ASCII is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.nonASCII(text)) {
            try IETF.RFC.`5322`.Message.ID.List(text)
        }
    }

    @Test(arguments: octets)
    func `reading a list stops before an octet that is not ASCII or refuses it`(_ bytes: [Byte]) {
        var input = bytes[...]
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            _ = try IETF.RFC.`5322`.Message.ID.List.read(&input)
            #expect(input.contains { $0.bitPattern >= 0x80 })
        } catch {
            guard case .nonASCII = error else {
                Issue.record("\(error)")
                return
            }
        }
    }

    #if Coder
        @Test(arguments: octets)
        func `the coder stops before an octet that is not ASCII or refuses it`(_ bytes: [Byte]) {
            var input = bytes[...]
            do throws(IETF.RFC.`5322`.Message.ID.Error) {
                _ = try IETF.RFC.`5322`.Message.ID.coder.parse(&input)
                #expect(input.contains { $0.bitPattern >= 0x80 })
            } catch {
                #expect(error == .nonASCII(Self.text(bytes)))
            }
        }
    #endif

    static func fault(_ text: String, _ code: ASCII.Code) -> IETF.RFC.`5322`.Message.ID.Error {
        .invalidCharacter(text, code: code, reason: "Not a message identifier (RFC 5322 3.6.4)")
    }

    static let faults: [(String, IETF.RFC.`5322`.Message.ID.Error)] = [
        ("a", .missingAtSign("a")),
        ("(a@b", fault("(a@b", .leftParenthesis)),
        ("<a@b> x", fault("<a@b> x", .x)),
        ("<a@b@c>", fault("<a@b@c>", .commercialAt)),
        ("<a b@c>", fault("<a b@c>", .b)),
        ("<a@b", fault("<a@b", .commercialAt)),
        ("<a@b>(c", fault("<a@b>(c", .commercialAt)),
        ("<a@[b>", fault("<a@[b>", .leftBracket)),
    ]

    @Test(arguments: faults)
    func `a fault names the character that stands in the way`(
        _ text: String,
        _ error: IETF.RFC.`5322`.Message.ID.Error
    ) {
        #expect(throws: error) { try IETF.RFC.`5322`.Message.ID(text) }
    }

    @Test
    func `reading an open comment fails`() {
        var input = [Byte](utf8: "(a")[...]
        #expect(throws: Self.fault("(a", .commercialAt)) { try IETF.RFC.`5322`.Message.ID.read(&input) }
    }

    @Test(.tags(.`rule msg-id`, .`rule id-left`, .`rule id-right`, .`rule no-fold-literal`))
    func `a unique part is dot-atom text and its domain may be written`() throws {
        let domain = try IETF.RFC.`5322`.Domain("x.test")
        let reason = "Unique part must be dot-atom-text (RFC 5322 3.6.4)"
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.emptyUniqueId) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "", domain: domain)
        }
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.nonASCII("é")) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "é", domain: domain)
        }
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.invalidCharacter("a..b", code: .period, reason: reason)) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "a..b", domain: domain)
        }
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.invalidCharacter("a.b c", code: .sp, reason: reason)) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "a.b c", domain: domain)
        }
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.notGenerable("[a]")) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "a", domain: .init("[a\u{1}]"))
        }
    }

    @Test(.tags(.`rule obs-id-left`, .`rule obs-id-right`))
    func `an identifier read in an obsolete form is not written`() throws {
        #expect(try !IETF.RFC.`5322`.Message.ID("<a@[b\\]]>").isGenerable)
        #if Coder
            #expect(throws: IETF.RFC.`5322`.Message.ID.Error.notGenerable("<\"a b\"@x.test>")) {
                try IETF.RFC.`5322`.Message.ID.coder.serialize(.init("<\"a b\"@x.test>"))
            }
        #endif
    }
}
