import Byte
import IETF_RFC_5322
import Testing

#if Coder
    import Coder
    import Serializer
#endif

@Suite
struct `IETF.RFC.5322.Address Tests` {

    @Test(.tags(.`section 3.4`, .`rule address`, .`rule mailbox`, .`rule name-addr`, .`rule angle-addr`, .`rule display-name`, .`rule mailbox-list`, .`rule address-list`))
    func `A.1.2 reads each form of mailbox`() throws {
        let from = try IETF.RFC.`5322`.Mailbox(#""Joe Q. Public" <john.q.public@example.com>"#)
        #expect(from.displayName == "Joe Q. Public")

        let to = try IETF.RFC.`5322`.Mailbox.List("Mary Smith <mary@x.test>, jdoe@example.org, Who? <one@y.test>")
        #expect(to.mailboxes.map(\.displayName) == ["Mary Smith", nil, "Who?"])
        #expect(to.mailboxes.map(\.address) == ["mary@x.test", "jdoe@example.org", "one@y.test"])

        let cc = try IETF.RFC.`5322`.Mailbox.List(#"<boss@nil.test>, "Giant; \"Big\" Box" <sysservices@example.net>"#)
        #expect(cc.mailboxes.map(\.displayName) == [nil, #"Giant; "Big" Box"#])
        #expect(cc.description == #"boss@nil.test, "Giant; \"Big\" Box" <sysservices@example.net>"#)
    }

    @Test(
        .tags(
            .`section 3.4`,
            .`rule address`,
            .`rule mailbox`,
            .`rule name-addr`,
            .`rule angle-addr`,
            .`rule display-name`,
            .`rule mailbox-list`,
            .`rule address-list`,
            .`rule group`,
            .`rule group-list`
        )
    )
    func `A.1.3 reads a group and an empty group`() throws {
        let text = "A Group:Ed Jones <c@a.test>,joe@where.test,John <jdoe@one.test>;"
        let to = try IETF.RFC.`5322`.Address.List(text)
        #expect(to.addresses.count == 1)
        #expect(to.addresses.first?.mailboxes.map(\.address) == ["c@a.test", "joe@where.test", "jdoe@one.test"])
        #expect(to.description == "A Group: Ed Jones <c@a.test>, joe@where.test, John <jdoe@one.test>;")

        let empty = try IETF.RFC.`5322`.Address("Undisclosed recipients:;")
        #expect(empty == .group(try IETF.RFC.`5322`.Group(displayName: "Undisclosed recipients")))
        #expect(empty.description == "Undisclosed recipients:;")
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
            try IETF.RFC.`5322`.Mailbox("Undisclosed recipients:;")
        }
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
            try IETF.RFC.`5322`.Mailbox("A Group:Ed Jones <c@a.test>;")
        }
    }

    @Test(
        .tags(
            .`section 2.2.2`,
            .`section 3.4`,
            .`rule address`,
            .`rule mailbox`,
            .`rule name-addr`,
            .`rule angle-addr`,
            .`rule display-name`,
            .`rule mailbox-list`,
            .`rule address-list`,
            .`rule group`,
            .`rule group-list`
        )
    )
    func `A.5 reads comments and folding between the tokens`() throws {
        let from = try IETF.RFC.`5322`.Mailbox(#"Pete(A nice \) chap) <pete(his account)@silly.test(his host)>"#)
        #expect(from.displayName == "Pete")
        #expect(from.address == "pete@silly.test")

        let to = try IETF.RFC.`5322`.Address(
            "A Group(Some people)\r\n     :Chris Jones <c@(Chris's host.)public.example>,\r\n         joe@example.org,\r\n  John <jdoe@one.test> (my dear friend); (the end of the group)"
        )
        #expect(to.mailboxes.map(\.address) == ["c@public.example", "joe@example.org", "jdoe@one.test"])
        #expect(to.mailboxes.map(\.displayName) == ["Chris Jones", nil, "John"])

        let cc = try IETF.RFC.`5322`.Address("(Empty list)(start)Hidden recipients  :(nobody(that I know))  ;")
        #expect(cc.description == "Hidden recipients:;")

        let legacy = try IETF.RFC.`5322`.Mailbox("joe@example.org (Joe)")
        #expect(legacy.address == "joe@example.org")
    }

    @Test(.tags(.`section 4.4`, .`rule obs-angle-addr`, .`rule obs-route`, .`rule obs-domain-list`, .`rule obs-mbox-list`, .`rule obs-addr-list`, .`rule obs-group-list`, .`rule obs-domain`))
    func `A.6.1 reads a route, empty members, a bare period and an obsolete domain`() throws {
        #expect(
            try IETF.RFC.`5322`.Mailbox("Joe Q. Public <john.q.public@example.com>").description
                == #""Joe Q. Public" <john.q.public@example.com>"#
        )
        let to = try IETF.RFC.`5322`.Address.List("Mary Smith <@node.test:mary@example.net>, , jdoe@test  . example")
        #expect(to.description == "Mary Smith <mary@example.net>, jdoe@test.example")
    }

    @Test(.tags(.`rule obs-domain`))
    func `A.6.3 reads comments inside a domain and a folded mailbox`() throws {
        let from = try IETF.RFC.`5322`.Mailbox("John Doe <jdoe@machine(comment).  example>")
        #expect(from.address == "jdoe@machine.example")
        let to = try IETF.RFC.`5322`.Mailbox("Mary Smith\r\n  \r\n          <mary@example.net>")
        #expect(to.description == "Mary Smith <mary@example.net>")
    }

    @Test(.tags(.`section 4.4`, .`rule obs-angle-addr`, .`rule obs-route`, .`rule obs-domain-list`, .`rule obs-mbox-list`, .`rule obs-addr-list`, .`rule obs-group-list`))
    func `lists take empty members and need one address`() throws {
        #expect(try IETF.RFC.`5322`.Mailbox.List(",, a@b.example ,,").mailboxes.count == 1)
        #expect(try IETF.RFC.`5322`.Group("g: , , ;").mailboxes.isEmpty)
        #expect(try IETF.RFC.`5322`.Mailbox("<@a.example,,@b.example:c@d.example>").address == "c@d.example")
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) { try IETF.RFC.`5322`.Address.List(" , ") }
    }

    @Test
    func `a phrase of several words has one meaning`() throws {
        for text in [#""John" "Doe" <a@b.example>"#, #""John" Doe <a@b.example>"#, "\"John\r\n Doe\" <a@b.example>"] {
            #expect(try IETF.RFC.`5322`.Mailbox(text).description == "John Doe <a@b.example>")
        }
    }

    @Test(
        .tags(.`section 3.4`, .`rule address`, .`rule mailbox`, .`rule name-addr`, .`rule angle-addr`, .`rule display-name`, .`rule mailbox-list`, .`rule address-list`),
        arguments: ["<a@b.example> junk", "Re: me <a@b.example>", "a@b.example c@d.example", "a@b@c"]
    )
    func `text after or before a mailbox is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) { try IETF.RFC.`5322`.Mailbox(text) }
    }

    @Test
    func `an empty display name is not written`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox(
            displayName: "",
            localPart: IETF.RFC.`5322`.Mailbox.LocalPart("one"),
            domain: IETF.RFC.`5322`.Domain("y.test")
        )
        #expect(mailbox.description == "one@y.test")
        #expect(try IETF.RFC.`5322`.Mailbox(#""" <one@y.test>"#).displayName == nil)
    }

    @Test(.tags(.`section 3.4.1`, .`rule addr-spec`, .`rule domain`, .`rule domain-literal`, .`rule dtext`))
    func `a domain is a host name, a dot-atom or a literal`() throws {
        let literal = try IETF.RFC.`5322`.Mailbox("user@[192.0.2.1]")
        #expect(literal.domain.literal == "192.0.2.1")
        #expect(literal.domain.host == nil)
        #expect(literal.description == "user@[192.0.2.1]")

        let folded = try IETF.RFC.`5322`.Domain("[ IPv6:2001:db8::1\r\n ]")
        #expect(folded.name == "[IPv6:2001:db8::1]")

        let underscored = try IETF.RFC.`5322`.Mailbox("a@my_host.example")
        #expect(underscored.domain.name == "my_host.example")
        #expect(underscored.domain.host == nil)

        #expect(try IETF.RFC.`5322`.Domain("example.com").host?.name == "example.com")

        let obsolete = try IETF.RFC.`5322`.Domain("[a\\]b]")
        #expect(obsolete.literal == "a]b")
        #expect(!obsolete.isGenerable)
        #expect(throws: IETF.RFC.`5322`.Domain.Error.self) { try IETF.RFC.`5322`.Domain("[a[b]") }
    }

    @Test(.tags(.`section 3.4.1`, .`rule addr-spec`, .`rule local-part`, .`rule obs-local-part`))
    func `a local part is equal and written by its meaning`() throws {
        let quoted = try IETF.RFC.`5322`.Mailbox.LocalPart(#""abc""#)
        #expect(quoted == (try IETF.RFC.`5322`.Mailbox.LocalPart("abc")))
        #expect(quoted.description == "abc")
        #expect(try IETF.RFC.`5322`.Mailbox.LocalPart(#""a b""#).description == #""a b""#)

        let mixed = try IETF.RFC.`5322`.Mailbox.LocalPart(#""a".b"#)
        #expect(mixed.value == "a.b")
        #expect(mixed.description == "a.b")
        #expect(try IETF.RFC.`5322`.Mailbox("john . (x) smith@example.com").localPart.value == "john.smith")
    }

    @Test
    func `an empty quoted local part is read`() throws {
        #expect(try IETF.RFC.`5322`.Mailbox(#"""@example.com"#).description == #"""@example.com"#)
    }

    @Test
    func `a control character in a quoted local part is read and never written`() throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("\"a\u{01}b\"@example.com")
        #expect(mailbox.localPart.value == "a\u{01}b")
        #expect(!mailbox.localPart.isGenerable)
        #expect(!mailbox.isGenerable)
        #expect(!mailbox.description.utf8.contains(1))
        #if Coder
            #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) {
                try IETF.RFC.`5322`.Mailbox.coder.serialize(mailbox)
            }
        #endif
    }

    @Test
    func `text after an address or a list is refused`() {
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax("a@x.test, b@x.test")) {
            try IETF.RFC.`5322`.Address("a@x.test, b@x.test")
        }
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax("a@x.test; b")) {
            try IETF.RFC.`5322`.Address.List("a@x.test; b")
        }
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax("a@x.test x")) {
            try IETF.RFC.`5322`.Mailbox.List("a@x.test x")
        }
        #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax(",")) { try IETF.RFC.`5322`.Mailbox.List(",") }
    }

    @Test
    func `an open comment is refused wherever an address is read`() {
        let error = IETF.RFC.`5322`.Mailbox.Error.token(.unterminatedComment)
        #expect(throws: error) { try IETF.RFC.`5322`.Address("(a") }
        #expect(throws: error) { try IETF.RFC.`5322`.Address.List("(a") }
        #expect(throws: error) { try IETF.RFC.`5322`.Mailbox.List("(a") }
        #expect(throws: error) { try IETF.RFC.`5322`.Mailbox("(a") }
        #expect(throws: error) { try IETF.RFC.`5322`.Mailbox("<a@x.test> (a") }
    }

    @Test
    func `an address is generable when its mailbox or group is, and a list when all are`() throws {
        let obsolete = "\"a\u{1}\"@x.test"
        #expect(try IETF.RFC.`5322`.Address("a@x.test").isGenerable)
        #expect(try !IETF.RFC.`5322`.Address(obsolete).isGenerable)
        #expect(try !IETF.RFC.`5322`.Address("g:" + obsolete + ";").isGenerable)
        #expect(try IETF.RFC.`5322`.Address.List("a@x.test, g:;").isGenerable)
        #expect(try !IETF.RFC.`5322`.Address.List("a@x.test, " + obsolete).isGenerable)
        #expect(!IETF.RFC.`5322`.Address.List([]).isGenerable)
        #expect(try !IETF.RFC.`5322`.Mailbox.List("a@x.test, " + obsolete).isGenerable)
    }
}
