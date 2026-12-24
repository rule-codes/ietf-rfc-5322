import Byte
import IETF_RFC_1123
import IETF_RFC_5322
import Testing

#if Coder
    import Coder
    import Cursor
    import Parser
    import Serializer
#endif

@Suite
struct `IETF.RFC.5322.Header+Line Tests` {

    @Test
    func `white space before the colon is accepted`() throws {
        let header = try IETF.RFC.`5322`.Header("Subject     : Saying Hello")
        #expect(header.name == .subject)
        #expect(header.value == "Saying Hello")
    }

    @Test
    func `a header name with a space in it is refused`() {
        #expect(throws: IETF.RFC.`5322`.Header.Error.self) {
            try IETF.RFC.`5322`.Header("My Header: x")
        }
    }

    @Test
    func `a body folded twice in a row is unfolded`() throws {
        let header = try IETF.RFC.`5322`.Header("Subject: This\r\n \r\n is a test")
        #expect(header.value == "This  is a test")
    }

    @Test
    func `obsolete characters are read and never written`() throws {
        let header = try IETF.RFC.`5322`.Header("Subject: a\u{0}b\u{1}c\rd\ne")
        #expect(header.value.rawValue == "a\u{0}b\u{1}c\rd\ne")
        #expect(!header.value.isGenerable)
        #expect(header.value.description == "abcde")
    }

    @Test
    func `a program still cannot make an obsolete value`() {
        #expect(throws: IETF.RFC.`5322`.Header.Value.Error.self) { try IETF.RFC.`5322`.Header.Value("a\nb") }
        #expect(throws: IETF.RFC.`5322`.Header.Value.Error.self) { try IETF.RFC.`5322`.Header.Value("a\u{1}b") }
        #expect(throws: IETF.RFC.`5322`.Header.Error.self) { try IETF.RFC.`5322`.Header("X: a\r\nBcc: b") }
    }

    @Test
    func `a message refuses a header that was read and may not be written`() throws {
        let header = try IETF.RFC.`5322`.Header("X-Read: a\u{1}b")
        #expect(throws: IETF.RFC.`5322`.Message.Error.ungenerableHeader(header.name)) {
            try message(subject: "x", additionalHeaders: [header])
        }
    }

    @Test
    func `control characters are refused in a subject and a display name`() throws {
        #expect(throws: IETF.RFC.`5322`.Message.Error.self) { try message(subject: "a\u{1}b") }
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
            try IETF.RFC.`5322`.Mailbox(displayName: "a\u{1}b", localPart: .init("a"), domain: .init("example.com"))
        }
    }

    @Test
    func `a line that cannot be folded under 998 characters is refused`() throws {
        #expect(throws: IETF.RFC.`5322`.Message.Error.lineTooLong(.subject)) {
            try message(subject: String(repeating: "a", count: 1200))
        }
    }

    #if Coder
        @Test
        func `a reader takes bare line breaks as content and stops at CRLF`() throws {
            var input = [Byte](utf8: "Subject \t: a\rb\nc\r\n d\r\nX: 1")[...]
            let header = try IETF.RFC.`5322`.Header.coder.parse(&input)
            #expect(header.name == .subject)
            #expect(header.value.rawValue == "a\rb\nc d")
            #expect(input == [Byte](utf8: "\r\nX: 1")[...])
        }

        @Test
        func `writing a value that was read with obsolete characters fails`() throws {
            let header = try IETF.RFC.`5322`.Header("Subject: a\u{1}b")
            #expect(throws: IETF.RFC.`5322`.Header.Error.self) {
                try IETF.RFC.`5322`.Header.coder.serialize(header)
            }
        }

        @Test
        func `a written subject that ends in spaces has no line of only spaces`() throws {
            let subject = String(repeating: "a", count: 60) + " b" + String(repeating: " ", count: 40)
            let written = try message(subject: subject).description
            #expect(!written.contains("\r\n \r\n"))
            #expect(written.contains("\r\n b" + String(repeating: " ", count: 40) + "\r\n"))
        }

        @Test
        func `the header coder folds and refuses what stays too long`() throws {
            let folded = try IETF.RFC.`5322`.Header(name: .subject, value: .init("This " + String(repeating: "is a test ", count: 10)))
            let bytes = try IETF.RFC.`5322`.Header.coder.serialize(folded)
            #expect(bytes.split(separator: Byte(bitPattern: 0x0A)).allSatisfy { $0.count <= 79 })
            var input = bytes[...]
            #expect(try IETF.RFC.`5322`.Header.coder.parse(&input) == folded)

            let long = try IETF.RFC.`5322`.Header(name: .subject, value: .init(String(repeating: "a", count: 1200)))
            #expect(throws: IETF.RFC.`5322`.Header.Error.lineTooLong(.subject)) {
                try IETF.RFC.`5322`.Header.coder.serialize(long)
            }

            let afterColon = try IETF.RFC.`5322`.Header(name: .subject, value: .init(String(repeating: "a", count: 995)))
            #expect(try IETF.RFC.`5322`.Header.coder.serialize(afterColon).starts(with: [Byte](utf8: "Subject:\r\n a")))
        }
    #endif
}

private func message(
    subject: String,
    additionalHeaders: IETF.RFC.`5322`.Headers = []
) throws(IETF.RFC.`5322`.Message.Error) -> IETF.RFC.`5322`.Message {
    let from: IETF.RFC.`5322`.Mailbox
    let date: IETF.RFC.`5322`.DateTime
    let id: IETF.RFC.`5322`.Message.ID
    do throws(any Swift.Error) {
        from = try .init("john.doe@example.com")
        date = .init(secondsSinceEpoch: 0)
        id = try .init("<1@example.com>")
    } catch {
        preconditionFailure("\(error)")
    }
    let originator: IETF.RFC.`5322`.Message.Originator
    do throws(IETF.RFC.`5322`.Message.Originator.Error) {
        originator = try .init(from: .init([.mailbox(from)]))
    } catch {
        preconditionFailure("\(error)")
    }
    return try .init(
        originator: originator,
        date: date,
        subject: subject,
        messageId: id,
        additionalHeaders: additionalHeaders
    )
}
