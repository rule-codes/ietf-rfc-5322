import ASCII
import Byte
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Header.Value Tests` {

    typealias Value = IETF.RFC.`5322`.Header.Value

    static let texts: [(String, String)] = [
        ("", ""), ("text", "text"), (" ", ""), (" \t text \t", "text \t"), ("a\tb ~", "a\tb ~"),
        ("a\r\n b", "a b"), ("\r\n b", "b"), ("a\r\n\tb\r\n c", "a\tb c"), ("a\r\n \r\n b", "a  b"),
    ]

    @Test(.tags(.`section 2.2.1`, .`rule unstructured`, .`rule obs-utext`, .`rule obs-unstruct`), arguments: texts)
    func `a value drops its folds and the white space before it`(_ text: String, _ value: String) throws {
        #expect(try Value(text).rawValue == value)
        #expect(try Value(ascii: [Byte](utf8: text)).rawValue == value)
    }

    static func fold(_ text: String) -> Value.Error {
        .invalidFolding(text, code: .cr, reason: "CRLF must be followed by WSP (space or tab) for folding")
    }

    static func loneReturn(_ text: String) -> Value.Error {
        .invalidCharacter(text, code: .cr, reason: "CR must be followed by LF")
    }

    static func loneFeed(_ text: String) -> Value.Error {
        .invalidCharacter(text, code: .lf, reason: "LF must be preceded by CR")
    }

    static func control(_ text: String, _ code: ASCII.Code) -> Value.Error {
        .invalidCharacter(text, code: code, reason: "Control characters not allowed (except HTAB)")
    }

    static let faults: [(String, Value.Error)] = [
        ("é", .nonASCII("é")), ("a\nb\u{80}", .nonASCII("a\nb\u{80}")),
        ("a\r\nb", fold("a\r\nb")), ("a\r\n", fold("a\r\n")), ("a\r\n \r\nb", fold("a\r\n \r\nb")),
        ("a\rb", loneReturn("a\rb")), ("a\r", loneReturn("a\r")), ("a\r\r\n b", loneReturn("a\r\r\n b")),
        ("a\nb", loneFeed("a\nb")), ("\n", loneFeed("\n")), ("\u{1}\nb", loneFeed("\u{1}\nb")),
        ("a\u{0}b", control("a\u{0}b", .nul)), (" a\r\n \u{7F}\u{1}", control("a \u{7F}\u{1}", .del)),
        ("\u{1F}", control("\u{1F}", .us)),
    ]

    @Test(arguments: faults)
    func `a value that may not be written is refused with its fault`(_ text: String, _ error: Value.Error) {
        #expect(throws: error) { try Value(text) }
        #expect(throws: error) { try Value(ascii: [Byte](utf8: text)) }
        #expect(Value(rawValue: text) == nil)
    }

    static let read: [(String, String)] = [
        ("a\rb\r", "a\rb\r"), ("a\r\r\n b", "a\r b"), (" \r\n \u{1}x", "\u{1}x"), ("\r x", "\r x"), ("a\nb", "a\nb"),
    ]

    @Test(arguments: read)
    func `reading a header keeps obsolete characters and drops folds`(_ text: String, _ value: String) throws {
        #expect(try IETF.RFC.`5322`.Header("X:" + text).value.rawValue == value)
    }

    @Test(arguments: ["a\r\nb", "a\r\n", "a\r\n \r\n"])
    func `reading a header refuses a line break without white space after it`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Header.Error.invalidValue(Self.fold(text))) {
            try IETF.RFC.`5322`.Header("X:" + text)
        }
    }

    @Test
    func `a value equals its text, and a number literal writes its digits`() throws {
        let value = try Value("text")
        #expect(value == "text")
        #expect(!(value == "Text"))
        #expect(value == (try Value(" text")))
        #expect(value != (try Value("other")))
        #expect((1.5 as Value).rawValue == "1.5")
        #expect(Value(rawValue: "text")?.isGenerable == true)
    }
}
