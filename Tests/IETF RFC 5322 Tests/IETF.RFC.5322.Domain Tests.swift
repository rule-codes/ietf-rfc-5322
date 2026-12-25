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
}
