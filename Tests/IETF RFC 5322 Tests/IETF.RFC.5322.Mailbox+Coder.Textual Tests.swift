#if Coder
    import Coder
    import IETF_RFC_5322
    import Testing

    @Suite struct `IETF.RFC.5322.Mailbox+Coder.Textual Tests` {

        @Test func `a mailbox is coded as its text`() throws {
            #expect(try IETF.RFC.`5322`.Mailbox(coded: "coen@example.com").coded == "coen@example.com")
        }

        @Test func `a text that is no mailbox is refused with the reason`() throws {
            let text = "no mailbox"
            let reason = try #require(throws: IETF.RFC.`5322`.Mailbox.Error.self) { try IETF.RFC.`5322`.Mailbox(text) }
            #expect(throws: Coder::Coder.Refusal(expected: "RFC 5322 mailbox", text: text, reason: reason)) { try IETF.RFC.`5322`.Mailbox(coded: text) }
        }
    }
#endif
