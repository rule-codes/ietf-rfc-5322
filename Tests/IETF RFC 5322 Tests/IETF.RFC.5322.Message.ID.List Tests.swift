import ASCII
import Byte
import Cursor
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Message.ID.List Tests` {

    @Test(arguments: ["(a", "@"])
    func `text that is neither an identifier nor a phrase is refused`(_ text: String) {
        let error = IETF.RFC.`5322`.Message.ID.Error.invalidCharacter(
            text,
            code: text == "@" ? .commercialAt : .leftParenthesis,
            reason: "Neither a message identifier nor a phrase (RFC 5322 4.5.4)"
        )
        #expect(throws: error) { try IETF.RFC.`5322`.Message.ID.List(text) }
    }

    @Test
    func `a list is generable when it holds identifiers that all are`() throws {
        #expect(try !IETF.RFC.`5322`.Message.ID.List("<a@x.test> <\"a b\"@x.test>").isGenerable)
        #expect(!IETF.RFC.`5322`.Message.ID.List([]).isGenerable)
    }

    @Test
    func `reading stops before an open comment`() throws {
        var input = [Byte](utf8: "Your letter (a")[...]
        #expect(try IETF.RFC.`5322`.Message.ID.List.read(&input).ids.isEmpty)
        #expect(input == [Byte](utf8: "Your letter (a")[...])
    }
}
