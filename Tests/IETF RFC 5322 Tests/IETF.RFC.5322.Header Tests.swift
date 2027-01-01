import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Header Tests` {

    @Test
    func `a header pairs a standard name with a value`() throws {
        let header = try IETF.RFC.`5322`.Header(name: .subject, value: .init("text/plain"))
        #expect(header.name == .subject)
        #expect(header.value == "text/plain")
    }

    @Test
    func `a header pairs a custom name with a value`() throws {
        let header = try IETF.RFC.`5322`.Header(
            name: .init("X-Custom-Header"),
            value: .init("custom value")
        )
        #expect(header.name.rawValue == "X-Custom-Header")
        #expect(header.value == "custom value")
    }

    @Test(.tags(.`section 2.2`, .`section 3.6.8`, .`rule optional-field`))
    func `a header reads from its field form`() throws {
        let header = try IETF.RFC.`5322`.Header("Subject: Hello")
        #expect(header.name == .subject)
        #expect(header.value == "Hello")
    }

    @Test(.tags(.`section 2.2`))
    func `header names compare case-insensitively`() throws {
        let lower = try IETF.RFC.`5322`.Header.Name("content-type")
        let mixed = try IETF.RFC.`5322`.Header.Name("Content-Type")
        let upper = try IETF.RFC.`5322`.Header.Name("CONTENT-TYPE")
        #expect(lower == mixed)
        #expect(mixed == upper)
    }

    @Test
    func `header names keep the spelling they were given`() throws {
        let name = try IETF.RFC.`5322`.Header.Name("X-Custom-Header")
        #expect(name.rawValue == "X-Custom-Header")
        #expect(name.description == "X-Custom-Header")
    }

    @Test
    func `the standard header names spell their RFC 5322 field names`() {
        #expect(IETF.RFC.`5322`.Header.Name.from.rawValue == "From")
        #expect(IETF.RFC.`5322`.Header.Name.to.rawValue == "To")
        #expect(IETF.RFC.`5322`.Header.Name.cc.rawValue == "Cc")
        #expect(IETF.RFC.`5322`.Header.Name.bcc.rawValue == "Bcc")
        #expect(IETF.RFC.`5322`.Header.Name.replyTo.rawValue == "Reply-To")
        #expect(IETF.RFC.`5322`.Header.Name.sender.rawValue == "Sender")
        #expect(IETF.RFC.`5322`.Header.Name.subject.rawValue == "Subject")
        #expect(IETF.RFC.`5322`.Header.Name.date.rawValue == "Date")
        #expect(IETF.RFC.`5322`.Header.Name.messageId.rawValue == "Message-ID")
        #expect(IETF.RFC.`5322`.Header.Name.inReplyTo.rawValue == "In-Reply-To")
        #expect(IETF.RFC.`5322`.Header.Name.references.rawValue == "References")
    }

    @Test
    func `the extension header names spell their field names`() {
        #expect(IETF.RFC.`5322`.Header.Name.xMailer.rawValue == "X-Mailer")
        #expect(IETF.RFC.`5322`.Header.Name.xPriority.rawValue == "X-Priority")
        #expect(IETF.RFC.`5322`.Header.Name.listUnsubscribe.rawValue == "List-Unsubscribe")
        #expect(IETF.RFC.`5322`.Header.Name.contentDisposition.rawValue == "Content-Disposition")
    }

    @Test
    func `a header renders as name, colon, space, value`() throws {
        let header = try IETF.RFC.`5322`.Header(name: .init("X-Test"), value: .init("test value"))
        #expect(header.description == "X-Test: test value")
    }

    @Test
    func `a header value keeps its semicolons`() throws {
        let header = try IETF.RFC.`5322`.Header(name: .subject, value: .init("RE: Meeting; Notes"))
        #expect(header.description == "Subject: RE: Meeting; Notes")
    }

    @Test
    func `a header value takes an integer literal`() {
        let header = IETF.RFC.`5322`.Header(name: .xPriority, value: 1)
        #expect(header.value == "1")
    }

    @Test
    func `a header list looks up a value by name`() throws {
        let headers: IETF.RFC.`5322`.Headers = try [.subject: .init("text/plain")]
        #expect(headers[.subject]?.rawValue == "text/plain")
        #expect(headers[.from] == nil)
    }

    @Test
    func `a header list sets a value by name`() throws {
        var headers = IETF.RFC.`5322`.Headers()
        headers[.subject] = try .init("text/html")
        #expect(headers.count == 1)
        #expect(headers[0].name == .subject)
        #expect(headers[0].value == "text/html")
    }

    @Test
    func `setting a value replaces every header of that name`() throws {
        var headers: IETF.RFC.`5322`.Headers = try [
            .init(name: .received, value: .init("server1")),
            .init(name: .received, value: .init("server2")),
        ]
        headers[.received] = try .init("server3")
        #expect(headers.count == 1)
        #expect(headers[0].value == "server3")
    }

    @Test
    func `setting nil removes the header`() throws {
        var headers: IETF.RFC.`5322`.Headers = try [.subject: .init("text/plain")]
        headers[.subject] = nil
        #expect(headers.isEmpty)
    }

    @Test
    func `a header list collects every header of a name`() throws {
        let headers: IETF.RFC.`5322`.Headers = try [
            .init(name: .received, value: .init("server1")),
            .init(name: .received, value: .init("server2")),
            .init(name: .subject, value: .init("text/plain")),
        ]
        let received = headers.all(.received)
        #expect(received.count == 2)
        #expect(received[0].value == "server1")
        #expect(received[1].value == "server2")
        #expect(headers.all(.from).isEmpty)
    }

    @Test
    func `a header list collects every value of a name`() throws {
        let headers: IETF.RFC.`5322`.Headers = try [
            .init(name: .received, value: .init("server1")),
            .init(name: .received, value: .init("server2")),
        ]
        let values = headers.values(for: .received)
        #expect(values.count == 2)
        #expect(values[0] == "server1")
        #expect(values[1] == "server2")
    }

    @Test
    func `a header list builds from a dictionary literal`() throws {
        let headers: IETF.RFC.`5322`.Headers = try [
            .from: .init("sender@example.com"),
            .to: .init("recipient@example.com"),
            .subject: .init("Test"),
        ]
        #expect(headers.count == 3)
        #expect(headers[.from]?.rawValue == "sender@example.com")
        #expect(headers[.to]?.rawValue == "recipient@example.com")
        #expect(headers[.subject]?.rawValue == "Test")
    }

    @Test
    func `headers with the same name and value are equal`() throws {
        let first = try IETF.RFC.`5322`.Header(name: .subject, value: .init("text/plain"))
        let second = try IETF.RFC.`5322`.Header(name: .subject, value: .init("text/plain"))
        #expect(first == second)
    }

    @Test
    func `headers with different values are not equal`() throws {
        let plain = try IETF.RFC.`5322`.Header(name: .subject, value: .init("text/plain"))
        let html = try IETF.RFC.`5322`.Header(name: .subject, value: .init("text/html"))
        #expect(plain != html)
    }

    @Test
    func `headers whose names differ only by case share a name`() throws {
        let first = try IETF.RFC.`5322`.Header(name: .init("X-Test"), value: .init("value"))
        let second = try IETF.RFC.`5322`.Header(name: .init("x-test"), value: .init("value"))
        #expect(first.name == second.name)
    }

    @Test
    func `text without a colon is no header`() {
        #expect(throws: IETF.RFC.`5322`.Header.Error.invalidFormat("Subject", reason: "Missing colon separator")) {
            try IETF.RFC.`5322`.Header("Subject")
        }
    }

    @Test
    func `the values of a name leave out those of other names`() throws {
        let headers = try IETF.RFC.`5322`.Headers([.init("A: 1"), .init("B: 2"), .init("a: 3")])
        #expect(try headers.values(for: .init("A")).map(\.rawValue) == ["1", "3"])
        #expect(try headers.all(.init("B")).map(\.description) == ["B: 2"])
    }

    @Test
    func `a position outside a header list stops the program`() async {
        await #expect(processExitsWith: .failure) { _ = IETF.RFC.`5322`.Headers()[0] }
        await #expect(processExitsWith: .failure) {
            var headers: IETF.RFC.`5322`.Headers = [.xPriority: 1]
            headers[1] = headers[0]
        }
        await #expect(processExitsWith: .failure) {
            var headers: IETF.RFC.`5322`.Headers = [.xPriority: 1]
            headers.replaceSubrange(0..<2, with: [])
        }
    }

    @Test
    func `the last position of a header list reads, takes a header and is replaced`() {
        var headers: IETF.RFC.`5322`.Headers = [.xPriority: 1, .precedence: 2]
        headers[1] = .init(name: .precedence, value: 3)
        #expect(headers[1].value == "3")
        headers.replaceSubrange(1..<2, with: [])
        #expect(headers.map(\.name) == [.xPriority])
    }
}
