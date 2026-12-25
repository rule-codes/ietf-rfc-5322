import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.DotAtom Tests` {

    @Test
    func `a dot-atom keeps its text`() throws {
        #expect(try IETF.RFC.`5322`.DotAtom("john.doe").description == "john.doe")
    }

    @Test(arguments: ["", ".a", "a.", "a..b", "a b"])
    func `text that is no dot-atom is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Token.Error.notGenerable(text)) {
            try IETF.RFC.`5322`.DotAtom(text)
        }
    }
}
