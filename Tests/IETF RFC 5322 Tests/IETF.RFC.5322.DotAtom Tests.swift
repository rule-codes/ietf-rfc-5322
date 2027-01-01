import Byte
import Cursor
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.DotAtom Tests` {

    @Test
    func `a dot-atom keeps its text`() throws {
        #expect(try IETF.RFC.`5322`.DotAtom("john.doe").description == "john.doe")
    }

    @Test(.tags(.`rule dot-atom-text`, .`rule dot-atom`), arguments: ["", ".a", "a.", "a..b", "a b"])
    func `text that is no dot-atom is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Token.Error.notGenerable(text)) {
            try IETF.RFC.`5322`.DotAtom(text)
        }
    }

    @Test(.tags(.`rule dot-atom-text`, .`rule dot-atom`))
    func `reading takes the longest dot-atom and nothing where there is none`() throws {
        var trailing = [Byte](utf8: " a.b.")[...]
        #expect(try IETF.RFC.`5322`.DotAtom.read(&trailing)?.text == "a.b")
        #expect(trailing == [Byte](utf8: ".")[...])
        var none = [Byte](utf8: "(c) @")[...]
        #expect(try IETF.RFC.`5322`.DotAtom.read(&none) == nil)
        #expect(none == [Byte](utf8: "(c) @")[...])
    }
}
