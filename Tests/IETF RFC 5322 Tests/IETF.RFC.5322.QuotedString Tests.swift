import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.QuotedString Tests` {

    @Test
    func `a quoted string built from text can be generated`() throws {
        #expect(try IETF.RFC.`5322`.QuotedString("a \"b\"").isGenerable)
    }
}
