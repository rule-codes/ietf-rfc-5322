import Byte
import IETF_RFC_5322
import Testing

#if Coder
    import Coder
    import Parser
#endif

@Suite
struct `IETF.RFC.5322.Message.ID Tests` {

    @Test
    func `an identifier has a left and a right side`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID(" (id) <5678.21-Nov-1997@example.com> (end)")
        #expect(identifier.idLeft == "5678.21-Nov-1997")
        #expect(identifier.idRight == "example.com")
        #expect(identifier.description == "<5678.21-Nov-1997@example.com>")
        #expect(try IETF.RFC.`5322`.Message.ID("a@[192.0.2.1]").idRight == "[192.0.2.1]")
    }

    @Test
    func `A.6.3 reads the obsolete identifier`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID("<1234   @   local(blah)  .machine .example>")
        #expect(identifier.description == "<1234@local.machine.example>")
        #expect(identifier.isGenerable)
    }

    @Test(arguments: [
        "<a@b@c>", "<@>", "<a@>", "<@b>", "<..@..>", "<a(b@c>", "<a<b@c>", "a@b>", "<a@b", "<a@b> x",
    ])
    func `text that is no identifier is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) { try IETF.RFC.`5322`.Message.ID(text) }
    }

    @Test
    func `a list reads one or more identifiers`() throws {
        let list = try IETF.RFC.`5322`.Message.ID.List("<a@x.test> <b@x.test>(c)\r\n <c@x.test><d@x.test>")
        #expect(list.ids.map(\.idLeft) == ["a", "b", "c", "d"])
        #expect(list.description == "<a@x.test> <b@x.test> <c@x.test> <d@x.test>")
        #expect(list.isGenerable)
    }

    @Test
    func `the phrases of the obsolete form are ignored`() throws {
        let list = try IETF.RFC.`5322`.Message.ID.List(
            #"Your message of "Tue, 1 Jul" <a@x.test> from John Q. Doe <b@x.test>"#
        )
        #expect(list.ids.map(\.idLeft) == ["a", "b"])
        #expect(try IETF.RFC.`5322`.Message.ID.List("your letter").ids.isEmpty)
    }

    @Test
    func `a list with a broken identifier is refused`() {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
            try IETF.RFC.`5322`.Message.ID.List("<a@x.test> <b@@x.test>")
        }
    }

    @Test
    func `an identifier with a quoted left side is read and not generated`() throws {
        let identifier = try IETF.RFC.`5322`.Message.ID(#"<"a b"@x.test>"#)
        #expect(identifier.idLeft == "a b")
        #expect(!identifier.isGenerable)
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
            try IETF.RFC.`5322`.Message.ID(uniqueId: "a b", domain: IETF.RFC.`5322`.Domain("x.test"))
        }
    }

    #if Coder
        @Test
        func `the coder reads a bracketed identifier and leaves the rest`() throws {
            var input = [Byte](utf8: "<a@x.test> <b@x.test>")[...]
            let identifier = try IETF.RFC.`5322`.Message.ID.coder.parse(&input)
            #expect(identifier.idLeft == "a")
            #expect(input == [Byte](utf8: "<b@x.test>")[...])
        }
    #endif
}
