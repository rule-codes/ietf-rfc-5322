import Byte
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Message.Raw Tests` {

    typealias Raw = IETF.RFC.`5322`.Message.Raw

    static func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
    }

    static let texts: [(String, [String], String?)] = [
        ("", [], nil),
        ("a: 1", ["a: 1"], nil),
        ("a: 1\r", ["a: 1\r"], nil),
        ("a: 1\r\nb: 2\n", ["a: 1", "b: 2"], nil),
        ("a: 1\r\n 2\n\t3\r\nb: 4\r\n", ["a: 1\r\n 2\n\t3", "b: 4"], nil),
        ("a: 1\r\r\n", ["a: 1\r"], nil),
        (" a: 1\r\nb: 2\r\n", [" a: 1", "b: 2"], nil),
        ("a: 1\r\n\r\n", ["a: 1"], ""),
        ("a: 1\n\nbody\r\n\r\nmore", ["a: 1"], "body\r\n\r\nmore"),
        ("\r\nbody", [], "body"),
        ("\nbody", [], "body"),
    ]

    @Test(.tags(.`section 2.1`), arguments: texts)
    func `a message splits into its fields and its body`(_ message: String, _ fields: [String], _ body: String?) {
        let raw = Raw([Byte](utf8: message))
        #expect(raw.fields.map(\.bytes).map(Self.text) == fields)
        #expect(raw.body.map(Self.text) == body)
    }

    static let fields: [(String, String?, String?)] = [
        ("abc", nil, nil), ("", nil, nil), ("a:", "a", ""), (":", nil, ""), ("a b: 1", nil, " 1"),
        ("a \t: 1:2", "a", " 1:2"), ("a:1\r\n 2\n 3\r4\r", "a", "1 2 3\r4\r"), ("a:\n\n", "a", ""),
    ]

    @Test(arguments: fields)
    func `a field has a name and an unfolded value where it has a colon`(
        _ text: String,
        _ name: String?,
        _ value: String?
    ) {
        let field = Raw.Field(bytes: [Byte](utf8: text))
        #expect(field.name?.rawValue == name)
        #expect(field.value.map(Self.text) == value)
    }

    @Test
    func `a field without a name or a colon is no header`() throws {
        let nameless = Raw.Field(bytes: [Byte](utf8: "a b: 1"))
        #expect(throws: Raw.Error.invalidName(nameless)) { try nameless.header() }
        let open = Raw.Field(bytes: [Byte](utf8: "a"))
        #expect(throws: Raw.Error.missingColon(open)) { try open.header() }
        let headers = try Raw([Byte](utf8: "a: 1\r\nb: 2\r\n")).headers()
        #expect(headers.map(\.description) == ["a: 1", "b: 2"])
    }
}
