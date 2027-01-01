import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Domain Tests` {

    @Test(arguments: ["example.com", "[192.0.2.1]"])
    func `a domain reads text and writes it again`(_ text: String) throws {
        #expect(try IETF.RFC.`5322`.Domain(text).description == text)
    }

    @Test
    func `text after a domain is refused`() {
        #expect(throws: IETF.RFC.`5322`.Domain.Error.invalid("example.com x")) {
            try IETF.RFC.`5322`.Domain("example.com x")
        }
    }

    static let faults: [(String, IETF.RFC.`5322`.Domain.Error)] = [
        ("(a", .token(.unterminatedComment)), ("[a", .invalid("[a")), ("[a[b]", .invalid("[a[b]")),
        ("a..b", .invalid("a..b")), ("a.", .invalid("a.")), ("", .invalid("")), ("[é]", .invalid("[é]")),
    ]

    @Test(.tags(.`rule domain`, .`rule domain-literal`, .`rule dtext`), arguments: faults)
    func `text that is no domain is refused with its fault`(_ text: String, _ error: IETF.RFC.`5322`.Domain.Error) {
        #expect(throws: error) { try IETF.RFC.`5322`.Domain(text) }
    }

    @Test(.tags(.`rule obs-dtext`))
    func `a literal holds its meaning and is written with its escapes`() throws {
        let domain = try IETF.RFC.`5322`.Domain("[!Z \r\n ^~\\[\u{1}]")
        #expect(domain.literal == "!Z^~[\u{1}")
        #expect(domain.name == "[!Z^~\\[]")
        #expect(!domain.isGenerable)
        #expect(domain.host == nil)
        #expect(try IETF.RFC.`5322`.Domain("[!Z^~]").isGenerable)
        #expect(try IETF.RFC.`5322`.Domain("a.example").literal == nil)
    }
}
