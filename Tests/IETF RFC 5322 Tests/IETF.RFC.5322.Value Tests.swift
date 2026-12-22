import Byte
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Value Tests` {

    @Test
    func `header names that differ only in case are one name`() {
        let lower = IETF.RFC.`5322`.Header.Name(rawValue: "subject")

        let typed: String = "SUBJECT"

        #expect(lower == .subject)
        #expect(IETF.RFC.`5322`.Header.Name.subject == typed)
        #expect(Set([IETF.RFC.`5322`.Header.Name.subject] + [lower].compactMap { $0 }).count == 1)
        #expect(IETF.RFC.`5322`.Header.Name(rawValue: "a:b") == nil)
    }

    @Test
    func `raw values are accepted only when they read`() {
        #expect(IETF.RFC.`5322`.Header.Value(rawValue: "Hello")?.rawValue == "Hello")
        #expect(IETF.RFC.`5322`.Header.Value(rawValue: "a\u{0}b") == nil)
        #expect(IETF.RFC.`5322`.Mailbox(rawValue: "john@example.com") != nil)
        #expect(IETF.RFC.`5322`.Mailbox(rawValue: "john") == nil)
    }

    @Test
    func `a value read from bytes keeps tabs and unfolds a folded line`() throws {
        #expect(try IETF.RFC.`5322`.Header.Value(ascii: [Byte](utf8: "a\tb")).rawValue == "a\tb")
        #expect(try IETF.RFC.`5322`.Header.Value("a\r\n\tb").rawValue == "a\tb")
    }

    @Test
    func `a floating point literal is its own text`() {
        let value: IETF.RFC.`5322`.Header.Value = 1.5

        #expect(value.rawValue == "1.5")
    }

    @Test
    func `a header of a list can be replaced in place`() throws {
        var headers: IETF.RFC.`5322`.Headers = [try IETF.RFC.`5322`.Header("Subject: one")]
        headers[0] = try IETF.RFC.`5322`.Header("Subject: two")

        #expect(headers[0].value.rawValue == "two")
    }

    @Test
    func `an error says which part of the message it is about`() {
        #expect(
            IETF.RFC.`5322`.Error.invalidFormat("x").description == "Invalid format: x"
        )
        #expect(
            IETF.RFC.`5322`.Error.invalidFieldName("a:b", reason: "colon").description
                == "Invalid field name 'a:b': colon"
        )
        #expect(IETF.RFC.`5322`.Error.dateTime(.invalidDay("40")).description.hasPrefix("DateTime error: "))
    }
}
