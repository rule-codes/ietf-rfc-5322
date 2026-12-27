import Byte
import Cursor
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Mailbox.List Tests` {

    @Test
    func `a list can be generated only when it holds a mailbox`() throws {
        #expect(try IETF.RFC.`5322`.Mailbox.List("a@x.test, b@x.test").isGenerable)
        #expect(!IETF.RFC.`5322`.Mailbox.List([]).isGenerable)
    }

    @Test
    func `reading a list without a mailbox takes nothing`() {
        var input = [Byte](utf8: " , ;")[...]
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax(" , ;")) {
            try IETF.RFC.`5322`.Mailbox.List.read(&input)
        }
        #expect(input == [Byte](utf8: " , ;")[...])
    }
}
