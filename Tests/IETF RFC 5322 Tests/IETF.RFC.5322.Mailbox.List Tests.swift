import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Mailbox.List Tests` {

    @Test
    func `a list can be generated only when it holds a mailbox`() throws {
        #expect(try IETF.RFC.`5322`.Mailbox.List("a@x.test, b@x.test").isGenerable)
        #expect(!IETF.RFC.`5322`.Mailbox.List([]).isGenerable)
    }
}
