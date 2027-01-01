import ASCII
import Byte
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Header.Name Tests` {

    typealias Name = IETF.RFC.`5322`.Header.Name

    static let faults: [(String, Name.Error)] = [
        ("", .empty), ("é", .nonASCII("é")),
        ("a:b", .invalidCharacter("a:b", code: .colon, reason: "Field name cannot contain colon")),
        ("a b", .invalidCharacter("a b", code: .sp, reason: "Must be printable ASCII except colon")),
        ("a\u{7F}", .invalidCharacter("a\u{7F}", code: .del, reason: "Must be printable ASCII except colon")),
    ]

    @Test(.tags(.`rule field-name`, .`rule ftext`), arguments: faults)
    func `text that is no field name is refused with its fault`(_ text: String, _ error: Name.Error) {
        #expect(throws: error) { try Name(text) }
        #expect(throws: error) { try Name(ascii: [Byte](utf8: text)) }
        #expect(Name(rawValue: text) == nil)
    }

    @Test
    func `names ignore the case of letters alone`() throws {
        #expect(try Name("AZ") == Name("az"))
        #expect(try Name("AZ").hashValue == Name("az").hashValue)
        #expect(try Name("AZ") == "aZ")
        #expect(try Name("@") != Name("`"))
        #expect(try Name("[") != Name("{"))
        #expect(try Name("a") != Name("ab"))
        #expect(Set([Name.to, try Name("TO"), .cc]).count == 2)
    }
}
