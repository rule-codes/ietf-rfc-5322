import Byte
import Cursor
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Comment Tests` {

    @Test
    func `a comment built from text can be generated`() throws {
        #expect(try IETF.RFC.`5322`.Comment("a (b)").isGenerable)
    }

    @Test
    func `text that may not be written makes no comment and no atom`() {
        #expect(throws: IETF.RFC.`5322`.Token.Error.notGenerable("a\nb")) { try IETF.RFC.`5322`.Comment("a\nb") }
        #expect(throws: IETF.RFC.`5322`.Token.Error.notGenerable("a b")) { try IETF.RFC.`5322`.Atom("a b") }
        #expect(throws: IETF.RFC.`5322`.Token.Error.notGenerable("")) { try IETF.RFC.`5322`.Atom("") }
    }

    @Test(.tags(.`rule ctext`, .`rule ccontent`, .`rule comment`, .`rule obs-ctext`))
    func `a comment holds nested comments to any depth, and obsolete control characters`() throws {
        let depth = 1_000
        let nested = String(repeating: "(", count: depth) + "\u{1}" + String(repeating: ")", count: depth)
        var input = [Byte](utf8: nested + "x")[...]
        let comment = try IETF.RFC.`5322`.Comment.read(&input)
        #expect(comment?.text.utf8.count == 2 * depth - 1)
        #expect(comment?.isGenerable == false)
        #expect(input == [Byte](utf8: "x")[...])
    }

    @Test(arguments: ["(é)", "(\u{0})", "(\n)"])
    func `a character that no comment holds is named and nothing is taken`(_ text: String) {
        let bytes = [Byte](utf8: text)
        var input = bytes[...]
        #expect(throws: IETF.RFC.`5322`.Token.Error.invalidCharacter(bytes[1])) {
            try IETF.RFC.`5322`.Comment.read(&input)
        }
        #expect(input == bytes[...])
    }
}
