#if Coder
    import Coder
    import IETF_RFC_5322
    import Testing

    @Suite struct `IETF.RFC.5322.DateTime+Coder.Textual Tests` {

        @Test func `a date-time is coded as its text`() throws {
            #expect(try IETF.RFC.`5322`.DateTime(coded: "Sat, 02 Jan 2027 14:19:05 +0100").coded == "Sat, 02 Jan 2027 14:19:05 +0100")
        }

        @Test func `a text that goes on after a date-time is refused with the reason`() throws {
            let text = "Sat, 02 Jan 2027 14:19:05 +0100 and more"
            let reason = try #require(throws: IETF.RFC.`5322`.DateTime.Error.self) { try IETF.RFC.`5322`.DateTime(text) }
            #expect(throws: Coder::Coder.Refusal(expected: "RFC 5322 date-time", text: text, reason: reason)) { try IETF.RFC.`5322`.DateTime(coded: text) }
        }
    }
#endif
