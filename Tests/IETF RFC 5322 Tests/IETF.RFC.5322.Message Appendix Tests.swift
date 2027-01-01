#if Coder
    import Byte
    import IETF_RFC_5322
    import Testing

    extension `IETF.RFC.5322.Message Tests` {
        @Suite
        struct Appendix {

            @Test(
                .tags(
                    .`section 3.5`,
                    .`rule message`,
                    .`section 3.6.1`,
                    .`rule orig-date`,
                    .`section 3.6.2`,
                    .`rule from`,
                    .`rule sender`,
                    .`section 3.6.5`,
                    .`rule subject`,
                    .`rule comments`,
                    .`rule keywords`
                )
            )
            func `A.1.1, one author to one recipient, and with a Sender`() throws {
                let written = """
                    From: John Doe <jdoe@machine.example>\r
                    To: Mary Smith <mary@example.net>\r
                    Subject: Saying Hello\r
                    Date: Fri, 21 Nov 1997 09:55:06 -0600\r
                    Message-ID: <1234@local.machine.example>\r
                    \r
                    This is a message just to say hello.\r
                    So, "Hello".
                    """
                #expect(try hello().description == written)
                #expect(
                    try hello(sender: "Michael Jones <mjones@machine.example>").description.contains(
                        "From: John Doe <jdoe@machine.example>\r\nSender: Michael Jones <mjones@machine.example>\r\nTo: "
                    )
                )
            }

            @Test(.tags(.`section 3.6.3`, .`rule to`, .`rule cc`, .`rule bcc`, .`section A.1.2`))
            func `A.1.2, different types of mailboxes`() throws {
                let message = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("\"Joe Q. Public\" <john.q.public@example.com>")),
                    destination: .init(
                        to: .init("Mary Smith <mary@x.test>, jdoe@example.org, Who? <one@y.test>"),
                        cc: .init(#"<boss@nil.test>, "Giant; \"Big\" Box" <sysservices@example.net>"#)
                    ),
                    date: .init("Tue, 1 Jul 2003 10:52:37 +0200"),
                    messageId: .init("<5678.21-Nov-1997@example.com>"),
                    body: [Byte](utf8: "Hi everyone.")
                )
                #expect(
                    message.description == """
                        From: "Joe Q. Public" <john.q.public@example.com>\r
                        To: Mary Smith <mary@x.test>, jdoe@example.org, Who? <one@y.test>\r
                        Cc: boss@nil.test, "Giant; \\"Big\\" Box" <sysservices@example.net>\r
                        Date: Tue, 01 Jul 2003 10:52:37 +0200\r
                        Message-ID: <5678.21-Nov-1997@example.com>\r
                        \r
                        Hi everyone.
                        """
                )
            }

            @Test(.tags(.`section A.1.3`))
            func `A.1.3, group addresses`() throws {
                let message = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("Pete <pete@silly.example>")),
                    destination: .init(
                        to: .init("A Group:Ed Jones <c@a.test>,joe@where.test,John <jdoe@one.test>;"),
                        cc: .init("Undisclosed recipients:;")
                    ),
                    date: .init("Thu, 13 Feb 1969 23:32:54 -0330"),
                    messageId: .init("<testabcd.1234@silly.example>"),
                    body: [Byte](utf8: "Testing.")
                )
                #expect(
                    message.description == """
                        From: Pete <pete@silly.example>\r
                        To: A Group: Ed Jones <c@a.test>, joe@where.test, John <jdoe@one.test>;\r
                        Cc: Undisclosed recipients:;\r
                        Date: Thu, 13 Feb 1969 23:32:54 -0330\r
                        Message-ID: <testabcd.1234@silly.example>\r
                        \r
                        Testing.
                        """
                )
            }

            @Test(.tags(.`rule reply-to`, .`section 3.6.4`, .`rule message-id`, .`rule in-reply-to`, .`rule references`, .`section A.2`))
            func `A.2, a message, its reply and the reply to that`() throws {
                let answer = IETF.RFC.`5322`.Message.Reply(answering: [try hello()])
                let second = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("Mary Smith <mary@example.net>")),
                    replyTo: .init("\"Mary Smith: Personal Account\" <smith@home.example>"),
                    destination: .init(to: answer.to),
                    date: .init("Fri, 21 Nov 1997 10:01:10 -0600"),
                    subject: answer.subject,
                    messageId: .init("<3456@example.net>"),
                    inReplyTo: answer.inReplyTo,
                    references: answer.references,
                    body: [Byte](utf8: "This is a reply to your hello.")
                )
                #expect(
                    second.description == """
                        From: Mary Smith <mary@example.net>\r
                        To: John Doe <jdoe@machine.example>\r
                        Reply-To: "Mary Smith: Personal Account" <smith@home.example>\r
                        Subject: Re: Saying Hello\r
                        Date: Fri, 21 Nov 1997 10:01:10 -0600\r
                        Message-ID: <3456@example.net>\r
                        In-Reply-To: <1234@local.machine.example>\r
                        References: <1234@local.machine.example>\r
                        \r
                        This is a reply to your hello.
                        """
                )
                let back = IETF.RFC.`5322`.Message.Reply(answering: [second])
                let third = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("John Doe <jdoe@machine.example>")),
                    destination: .init(to: back.to),
                    date: .init("Fri, 21 Nov 1997 11:00:00 -0600"),
                    subject: back.subject,
                    messageId: .init("<abcd.1234@local.machine.test>"),
                    inReplyTo: back.inReplyTo,
                    references: back.references,
                    body: [Byte](utf8: "This is a reply to your reply.")
                )
                #expect(
                    third.description == """
                        From: John Doe <jdoe@machine.example>\r
                        To: "Mary Smith: Personal Account" <smith@home.example>\r
                        Subject: Re: Saying Hello\r
                        Date: Fri, 21 Nov 1997 11:00:00 -0600\r
                        Message-ID: <abcd.1234@local.machine.test>\r
                        In-Reply-To: <3456@example.net>\r
                        References: <1234@local.machine.example> <3456@example.net>\r
                        \r
                        This is a reply to your reply.
                        """
                )
            }

            @Test(
                .tags(
                    .`section 3.6`,
                    .`rule fields`,
                    .`section 3.6.6`,
                    .`rule resent-date`,
                    .`rule resent-from`,
                    .`rule resent-sender`,
                    .`rule resent-to`,
                    .`rule resent-cc`,
                    .`rule resent-msg-id`,
                    .`section A.3`
                )
            )
            func `A.3, resent blocks stand first, the newest first`() throws {
                let earlier = IETF.RFC.`5322`.Message.Resent(
                    date: try .init("Mon, 24 Nov 1997 14:22:01 -0800"),
                    originator: try .init(from: .init("Mary Smith <mary@example.net>")),
                    destination: try .init(to: .init("Jane Brown <j-brown@other.example>")),
                    messageId: try .init("<78910@example.net>")
                )
                let block = """
                    Resent-From: Mary Smith <mary@example.net>\r
                    Resent-To: Jane Brown <j-brown@other.example>\r
                    Resent-Date: Mon, 24 Nov 1997 14:22:01 -0800\r
                    Resent-Message-ID: <78910@example.net>\r

                    """
                let original = try hello().description
                #expect(try hello(blocks: [.resent(earlier)]).description == block + original)

                let later = IETF.RFC.`5322`.Message.Resent(
                    date: try .init("Tue, 25 Nov 1997 08:00:00 -0800"),
                    originator: try .init(from: .init("a@example.net, b@example.net"), sender: .init("c@example.net")),
                    destination: try .init(to: nil, cc: .init("d@example.net"), bcc: .init("e@example.net"))
                )
                let above = """
                    Resent-From: a@example.net, b@example.net\r
                    Resent-Sender: c@example.net\r
                    Resent-Cc: d@example.net\r
                    Resent-Date: Tue, 25 Nov 1997 08:00:00 -0800\r

                    """
                #expect(try hello(blocks: [.resent(later), .resent(earlier)]).description == above + block + original)
            }

            @Test(.tags(.`section 3.6`, .`rule fields`, .`section 3.6.7`, .`rule trace`, .`rule return`, .`rule path`, .`rule received`, .`rule received-token`, .`section A.4`))
            func `A.4, trace fields stand first and keep their order`() throws {
                let last = IETF.RFC.`5322`.Message.Received(
                    tokens: [
                        try word("from"), .domain(try .init("x.y.test")),
                        try word("by"), .domain(try .init("example.net")),
                        try word("via"), try word("TCP"),
                        try word("with"), try word("ESMTP"),
                        try word("id"), try word("ABC12345"),
                        try word("for"), .angle(localPart: try .init("mary"), domain: try .init("example.net")),
                    ],
                    date: try .init("21 Nov 1997 10:05:43 -0600")
                )
                let first = IETF.RFC.`5322`.Message.Received(
                    tokens: [
                        try word("from"), .domain(try .init("node.example")),
                        try word("by"), .domain(try .init("x.y.test")),
                    ],
                    date: try .init("21 Nov 1997 10:01:22 -0600")
                )
                let trace = try IETF.RFC.`5322`.Message.Trace(
                    returnPath: .address(localPart: .init("jdoe"), domain: .init("node.example")),
                    received: [last, first],
                    additionalHeaders: [.init(name: .init("X-Scan"), value: .init("clean"))]
                )
                let above = """
                    Return-Path: <jdoe@node.example>\r
                    Received: from x.y.test by example.net via TCP with ESMTP id ABC12345 for\r
                     <mary@example.net>; Fri, 21 Nov 1997 10:05:43 -0600\r
                    Received: from node.example by x.y.test; Fri, 21 Nov 1997 10:01:22 -0600\r
                    X-Scan: clean\r

                    """
                let original = try hello().description
                #expect(try hello(blocks: [.trace(trace)]).description == above + original)
                #expect(IETF.RFC.`5322`.Message.Path.empty.description == "<>")
            }

            @Test(.tags(.`section 3.6.2`, .`rule from`, .`rule sender`))
            func `RFC 6854, groups in From and several authors with a Sender`() throws {
                #expect(try written(from: "Nightly Monitor Robot:;").hasPrefix("From: Nightly Monitor Robot:;\r\n"))
                #expect(
                    try written(from: "ben@example.com,carol@example.com", sender: "dave@example.com")
                        .hasPrefix("From: ben@example.com, carol@example.com\r\nSender: dave@example.com\r\n")
                )
                #expect(
                    try written(from: "Managing Partners:ben@example.com,carol@example.com;", sender: "dave@example.com")
                        .hasPrefix(
                            "From: Managing Partners: ben@example.com, carol@example.com;\r\nSender: dave@example.com\r\n"
                        )
                )
            }

            @Test(.tags(.`section 3.6.5`, .`rule subject`, .`rule comments`, .`rule keywords`))
            func `Comments and Keywords are written each time they stand`() throws {
                let message = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("a@example.com")),
                    date: .init(secondsSinceEpoch: 0),
                    comments: ["first", "second"],
                    keywords: [.init([.init("swift"), .init("e-mail, too")]), .init([.init("third")])]
                )
                #expect(message.description.contains("Comments: first\r\nComments: second\r\n"))
                #expect(message.description.contains("Keywords: swift, \"e-mail, too\"\r\nKeywords: third\r\n"))
            }

            @Test(.tags(.`section 3.6.3`, .`rule to`, .`rule cc`, .`rule bcc`, .`section 5`))
            func `Bcc is removed, kept or emptied, and an empty one may be written`() throws {
                var message = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("a@example.com")),
                    destination: .init(to: nil, bcc: .init("hidden@example.com")),
                    date: .init(secondsSinceEpoch: 0)
                )
                #expect(!message.description.contains("Bcc"))
                message.bccCopy = .kept
                #expect(message.description.contains("Bcc: hidden@example.com\r\n"))
                message.bccCopy = .emptied
                #expect(message.description.contains("Bcc: \r\n"))
                #expect(!message.description.contains("hidden"))

                let empty = try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init("a@example.com")),
                    destination: .init(to: nil, bcc: .init([])),
                    date: .init(secondsSinceEpoch: 0),
                    bccCopy: .kept
                )
                #expect(empty.description.contains("Bcc: \r\n"))
            }

            private func word(_ text: String) throws -> IETF.RFC.`5322`.Message.Received.Token {
                .word(.atom(try .init(text)))
            }

            private func hello(
                sender: String? = nil,
                blocks: [IETF.RFC.`5322`.Message.Block] = []
            ) throws -> IETF.RFC.`5322`.Message {
                try .init(
                    originator: .init(
                        from: .init("John Doe <jdoe@machine.example>"),
                        sender: sender.map { try .init($0) }
                    ),
                    destination: .init(to: .init("Mary Smith <mary@example.net>")),
                    date: .init("Fri, 21 Nov 1997 09:55:06 -0600"),
                    subject: "Saying Hello",
                    messageId: .init("<1234@local.machine.example>"),
                    blocks: blocks,
                    body: [Byte](utf8: "This is a message just to say hello.\r\nSo, \"Hello\".")
                )
            }

            private func written(from: String, sender: String? = nil) throws -> String {
                try IETF.RFC.`5322`.Message(
                    originator: .init(from: .init(from), sender: sender.map { try .init($0) }),
                    date: .init(secondsSinceEpoch: 0)
                ).description
            }
        }
    }
#endif
