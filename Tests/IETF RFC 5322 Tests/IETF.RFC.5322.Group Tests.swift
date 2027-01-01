import Byte
import Cursor
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Group Tests` {

    typealias Group = IETF.RFC.`5322`.Group

    @Test
    func `a group needs a display name that may be written`() {
        let reason = "must not contain a bare CR or LF (RFC 5322 header-injection guard)"
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidDisplayName("a\nb", reason: reason)) {
            try Group(displayName: "a\nb")
        }
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidDisplayName("", reason: "a group has a display name")) {
            try Group(displayName: "")
        }
    }

    static let faults: [(String, IETF.RFC.`5322`.Mailbox.Error)] = [
        ("(g:;", .token(.unterminatedComment)),
        ("a@b.example", .invalidSyntax("a@b.example")),
        ("g: a@b.example x", .invalidSyntax("x")),
        ("g: (a;", .token(.unterminatedComment)),
        ("g:;(a", .token(.unterminatedComment)),
    ]

    @Test(.tags(.`rule group`, .`rule group-list`), arguments: faults)
    func `reading text that is no group fails and takes nothing`(
        _ text: String,
        _ error: IETF.RFC.`5322`.Mailbox.Error
    ) {
        var input = [Byte](utf8: text)[...]
        #expect(throws: error) { try Group.read(&input) }
        #expect(input == [Byte](utf8: text)[...])
    }

    @Test
    func `text after a group is refused`() {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax("g:; x")) { try Group("g:; x") }
    }

    @Test
    func `a group is generable when its name and each member are`() throws {
        #expect(try Group("g: a@b.example;").isGenerable)
        #expect(try !Group("g: \"a\u{1}\"@b.example;").isGenerable)
        #expect(try !Group("\"g\u{1}\": a@b.example;").isGenerable)
        #expect(try !Group("\"\": a@b.example;").isGenerable)
    }
}
