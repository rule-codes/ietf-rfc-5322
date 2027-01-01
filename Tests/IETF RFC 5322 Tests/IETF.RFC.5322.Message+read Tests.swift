#if Coder
    import Byte
    import IETF_RFC_5322
    import Testing

    @Suite
    struct `IETF.RFC.5322.Message+read Tests` {

        @Test(.tags(.`section 3.6.1`, .`rule orig-date`))
        func `A.1.1, one author to one recipient, and with a Sender`() throws {
            let message = try read(Self.hello)
            #expect(message.originator.from.description == "John Doe <jdoe@machine.example>")
            #expect(message.destination.to?.description == "Mary Smith <mary@example.net>")
            #expect(message.subject == "Saying Hello")
            #expect(message.date.description == "Fri, 21 Nov 1997 09:55:06 -0600")
            #expect(message.messageId?.description == "<1234@local.machine.example>")
            #expect(message.body == bytes("This is a message just to say hello.\r\nSo, \"Hello\"."))
            try same(message)

            let sent = try read("Sender: Michael Jones <mjones@machine.example>\r\n" + Self.hello)
            #expect(sent.originator.sender?.description == "Michael Jones <mjones@machine.example>")
            try same(sent)
        }

        @Test(.tags(.`section A.1.2`))
        func `A.1.2, different types of mailboxes`() throws {
            let message = try read(
                """
                From: "Joe Q. Public" <john.q.public@example.com>\r
                To: Mary Smith <mary@x.test>, jdoe@example.org, Who? <one@y.test>\r
                Cc: <boss@nil.test>, "Giant; \\"Big\\" Box" <sysservices@example.net>\r
                Date: Tue, 1 Jul 2003 10:52:37 +0200\r
                Message-ID: <5678.21-Nov-1997@example.com>\r
                \r
                Hi everyone.
                """
            )
            #expect(message.originator.from.addresses.flatMap(\.mailboxes).map(\.displayName) == ["Joe Q. Public"])
            #expect(message.destination.to?.addresses.count == 3)
            #expect(message.destination.cc?.addresses.flatMap(\.mailboxes).last?.displayName == #"Giant; "Big" Box"#)
            try same(message)
        }

        @Test(.tags(.`section A.1.3`))
        func `A.1.3, group addresses`() throws {
            let message = try read(
                """
                From: Pete <pete@silly.example>\r
                To: A Group:Ed Jones <c@a.test>,joe@where.test,John <jdoe@one.test>;\r
                Cc: Undisclosed recipients:;\r
                Date: Thu, 13 Feb 1969 23:32:54 -0330\r
                Message-ID: <testabcd.1234@silly.example>\r
                \r
                Testing.
                """
            )
            #expect(message.destination.to?.addresses.flatMap(\.mailboxes).count == 3)
            #expect(message.destination.cc?.description == "Undisclosed recipients:;")
            try same(message)
        }

        @Test(.tags(.`rule reply-to`, .`section 3.6.4`, .`rule message-id`, .`rule in-reply-to`, .`rule references`, .`section A.2`))
        func `A.2, a message, its reply and the reply to that`() throws {
            let second = try read(
                """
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
            #expect(second.replyTo?.description == #""Mary Smith: Personal Account" <smith@home.example>"#)
            #expect(second.inReplyTo?.ids.map(\.description) == ["<1234@local.machine.example>"])
            #expect(second.references == second.inReplyTo)
            let third = try read(
                """
                To: "Mary Smith: Personal Account" <smith@home.example>\r
                From: John Doe <jdoe@machine.example>\r
                Subject: Re: Saying Hello\r
                Date: Fri, 21 Nov 1997 11:00:00 -0600\r
                Message-ID: <abcd.1234@local.machine.test>\r
                In-Reply-To: <3456@example.net>\r
                References: <1234@local.machine.example> <3456@example.net>\r
                \r
                This is a reply to your reply.
                """
            )
            #expect(third.references?.ids.count == 2)
            try same(try read(Self.hello))
            try same(second)
            try same(third)
        }

        @Test(.tags(.`section 3.6.6`, .`rule resent-date`, .`rule resent-from`, .`rule resent-sender`, .`rule resent-to`, .`rule resent-cc`, .`rule resent-msg-id`, .`section A.3`))
        func `A.3, resent fields`() throws {
            let block = """
                Resent-From: Mary Smith <mary@example.net>\r
                Resent-To: Jane Brown <j-brown@other.example>\r
                Resent-Date: Mon, 24 Nov 1997 14:22:01 -0800\r
                Resent-Message-ID: <78910@example.net>\r

                """
            let message = try read(block + Self.hello)
            guard case .resent(let resent)? = message.blocks.first else {
                Issue.record("no resent block")
                return
            }
            #expect(message.blocks.count == 1)
            #expect(resent.messageId?.description == "<78910@example.net>")
            #expect(resent.destination.to?.description == "Jane Brown <j-brown@other.example>")
            try same(message)

            let twice = try read(block + block + Self.hello)
            #expect(twice.blocks.count == 2)
            try same(twice)
        }

        @Test(.tags(.`section 3.6.7`, .`rule trace`, .`rule return`, .`rule path`, .`rule received`, .`rule received-token`, .`section A.4`))
        func `A.4, trace fields`() throws {
            let message = try read(
                """
                Received: from x.y.test\r
                   by example.net\r
                   via TCP\r
                   with ESMTP\r
                   id ABC12345\r
                   for <mary@example.net>;  21 Nov 1997 10:05:43 -0600\r
                Received: from node.example by x.y.test; 21 Nov 1997 10:01:22 -0600\r
                From: John Doe <jdoe@node.example>\r
                To: Mary Smith <mary@example.net>\r
                Subject: Saying Hello\r
                Date: Fri, 21 Nov 1997 09:55:06 -0600\r
                Message-ID: <1234@local.node.example>\r
                \r
                This is a message just to say hello.\r
                So, "Hello".
                """
            )
            guard case .trace(let trace)? = message.blocks.first else {
                Issue.record("no trace block")
                return
            }
            #expect(trace.received.count == 2)
            #expect(trace.received.first?.tokens.count == 12)
            #expect(trace.received.last?.date?.description == "Fri, 21 Nov 1997 10:01:22 -0600")
            try same(message)
        }

        @Test(
            .tags(.`section A.5`),
            arguments: [
                "<pete@silly.test(his host)>",
                "<pete(his account)@silly.test(his host)>",
            ]
        )
        func `A.5, white space and comments, and errata 2515 and 2579`(pete: String) throws {
            for chris in ["<c@(Chris's host.)public.example>", "<c@public.example(Chris's host.)>"] {
                let message = try read(
                    """
                    From: Pete(A nice \\) chap) \(pete)\r
                    To:A Group(Some people)\r
                         :Chris Jones \(chris),\r
                             joe@example.org,\r
                      John <jdoe@one.test> (my dear friend); (the end of the group)\r
                    Cc:(Empty list)(start)Hidden recipients  :(nobody(that I know))  ;\r
                    Date: Thu,\r
                          13\r
                            Feb\r
                              1969\r
                          23:32\r
                                   -0330 (Newfoundland Time)\r
                    Message-ID:              <testabcd.1234@silly.test>\r
                    \r
                    Testing.
                    """
                )
                #expect(message.originator.from.description == "Pete <pete@silly.test>")
                #expect(
                    message.destination.to?.addresses.flatMap(\.mailboxes).map(\.address)
                        == ["c@public.example", "joe@example.org", "jdoe@one.test"]
                )
                #expect(message.destination.cc?.description == "Hidden recipients:;")
                #expect(message.date.description == "Thu, 13 Feb 1969 23:32:00 -0330")
                #expect(message.messageId?.description == "<testabcd.1234@silly.test>")
                try same(message)
            }
        }

        @Test(.tags(.`section 3.1`, .`section 4`, .`section A.6.1`))
        func `A.6.1, obsolete addressing`() throws {
            let message = try read(
                """
                From: Joe Q. Public <john.q.public@example.com>\r
                To: Mary Smith <@node.test:mary@example.net>, , jdoe@test  . example\r
                Date: Tue, 1 Jul 2003 10:52:37 +0200\r
                Message-ID: <5678.21-Nov-1997@example.com>\r
                \r
                Hi everyone.
                """
            )
            #expect(message.originator.from.description == #""Joe Q. Public" <john.q.public@example.com>"#)
            #expect(message.destination.to?.description == "Mary Smith <mary@example.net>, jdoe@test.example")
            try same(message)
        }

        @Test(.tags(.`section A.6.2`))
        func `A.6.2, an obsolete date`() throws {
            let message = try read(
                """
                From: John Doe <jdoe@machine.example>\r
                To: Mary Smith <mary@example.net>\r
                Subject: Saying Hello\r
                Date: 21 Nov 97 09:55:06 GMT\r
                Message-ID: <1234@local.machine.example>\r
                \r
                This is a message just to say hello.\r
                So, "Hello".
                """
            )
            #expect(message.date.description == "Fri, 21 Nov 1997 09:55:06 +0000")
            try same(message)
        }

        @Test(.tags(.`section 3.1`, .`section 4`, .`section A.6.3`))
        func `A.6.3, obsolete white space and comments, with the line of two spaces`() throws {
            let message = try read(
                """
                From  : John Doe <jdoe@machine(comment).  example>\r
                To    : Mary Smith\r
                \u{20}\u{20}\r
                          <mary@example.net>\r
                Subject     : Saying Hello\r
                Date  : Fri, 21 Nov 1997 09(comment):   55  :  06 -0600\r
                Message-ID  : <1234   @   local(blah)  .machine .example>\r
                \r
                This is a message just to say hello.\r
                So, "Hello".
                """
            )
            #expect(message.originator.from.description == "John Doe <jdoe@machine.example>")
            #expect(message.destination.to?.description == "Mary Smith <mary@example.net>")
            #expect(message.date.description == "Fri, 21 Nov 1997 09:55:06 -0600")
            #expect(message.messageId?.description == "<1234@local.machine.example>")
            try same(message)
        }

        @Test(.tags(.`section 3.6.7`, .`rule trace`, .`rule return`, .`rule path`, .`rule received`, .`rule received-token`))
        func `a Return-Path with an address is read`() throws {
            let message = try read(
                """
                Return-Path: <back@example.com>\r
                Received: from a.example by b.example\r
                From: a@example.com\r
                Date: Thu, 1 Jan 1970 00:00:00 +0000\r
                \r

                """
            )
            guard case .trace(let trace) = message.blocks.first else {
                Issue.record("blocks")
                return
            }
            #expect(trace.returnPath?.description == "<back@example.com>")
            try same(message)
        }

        @Test(.tags(.`section 2.1`, .`section 3.5`, .`rule message`))
        func `a message without a body and one with an empty body are told apart`() throws {
            let head = "From: a@example.com\r\nDate: Thu, 1 Jan 1970 00:00:00 +0000\r\n"
            let without = try read(head)
            let empty = try read(head + "\r\n")
            #expect(!without.hasBody)
            #expect(empty.hasBody)
            #expect(without.body.isEmpty && empty.body.isEmpty)
            #expect(without != empty)
            #expect(IETF.RFC.`5322`.Message.Raw(bytes(head)).body == nil)
            #expect(IETF.RFC.`5322`.Message.Raw(bytes(head + "\r\n")).body == [])
            try same(without)
            try same(empty)
        }

        @Test(.tags(.`section 2.2.1`, .`rule unstructured`, .`rule obs-utext`, .`rule obs-unstruct`))
        func `a header section is read in order with every field kept`() throws {
            let raw = IETF.RFC.`5322`.Message.Raw(
                bytes("X-B: 2\r\nSubject : one\r\n two\r\nX-A: 1\r\nX-B: 3\r\n\r\nbody")
            )
            let headers = try raw.headers()
            #expect(headers.map(\.name.rawValue) == ["X-B", "Subject", "X-A", "X-B"])
            #expect(headers.map(\.value.rawValue) == ["2", "one two", "1", "3"])
            #expect(raw.body == bytes("body"))
        }

        @Test
        func `a bare LF ends a header line and the empty line`() throws {
            let message = try read("From: a@example.com\nDate: Thu, 1 Jan 1970\n 00:00:00 +0000\nSubject: hi\n\nbody\n")
            #expect(message.subject == "hi")
            #expect(message.body == bytes("body\n"))
            try same(message)
        }

        @Test(.tags(.`rule obs-body`))
        func `a body with bare CR, bare LF or NUL is read and written as it is`() throws {
            let body = "a\rb\nc\u{0}d\r\n\r"
            let message = try read("From: a@example.com\r\nDate: Thu, 1 Jan 1970 00:00:00 +0000\r\n\r\n" + body)
            #expect(message.body == bytes(body))
            try same(message)
        }

        @Test
        func `lines of any length are read and written again`() throws {
            let word = String(repeating: "a", count: 2000)
            let message = try read(
                "From: a@example.com\r\nDate: Thu, 1 Jan 1970 00:00:00 +0000\r\nSubject: \(word)\r\nX-Long: \(word)\r\n\r\n\(word)"
            )
            #expect(message.subject == word)
            #expect(message.body.count == 2000)
            try same(message)
        }

        @Test(
            .tags(
                .`section 4.5`,
                .`section 4.5.1`,
                .`section 4.5.2`,
                .`section 4.5.5`,
                .`section 4.5.8`,
                .`rule obs-fields`,
                .`rule obs-orig-date`,
                .`rule obs-from`,
                .`rule obs-sender`,
                .`rule obs-reply-to`,
                .`rule obs-subject`,
                .`rule obs-comments`,
                .`rule obs-keywords`,
                .`rule obs-optional`,
                .`section 4.5.3`,
                .`rule obs-to`,
                .`rule obs-cc`,
                .`rule obs-bcc`
            )
        )
        func `fields stand in any order, To, Cc and Bcc are joined, and no other field is lost`() throws {
            let message = try read(
                """
                To: a@example.com\r
                Subject: first\r
                Cc: c@example.com\r
                Bcc: (nobody)\r
                Date: Thu, 1 Jan 1970 00:00:00 +0000\r
                From : f@example.com\r
                Subject: second\r
                To: b@example.com\r
                X-Other: kept\r
                Cc: d@example.com\r
                Comments: one\r
                Keywords: , x, ,y,\r
                In-Reply-To: a phrase <1@x.test> "and another" <2@x.test>\r
                \r

                """
            )
            #expect(message.destination.to?.description == "a@example.com, b@example.com")
            #expect(message.destination.cc?.description == "c@example.com, d@example.com")
            #expect(message.destination.bcc?.addresses == [])
            #expect(message.subject == "first")
            #expect(message.additionalHeaders.map(\.value.rawValue) == ["second", "kept"])
            #expect(message.keywords.map(\.description) == ["x, y"])
            #expect(message.inReplyTo?.ids.map(\.description) == ["<1@x.test>", "<2@x.test>"])
            try same(message)
        }

        @Test(
            .tags(
                .`section 4.5.6`,
                .`rule obs-resent-from`,
                .`rule obs-resent-send`,
                .`rule obs-resent-date`,
                .`rule obs-resent-to`,
                .`rule obs-resent-cc`,
                .`rule obs-resent-bcc`,
                .`rule obs-resent-mid`,
                .`rule obs-resent-rply`,
                .`section 4.5.7`,
                .`rule obs-return`,
                .`rule obs-received`
            )
        )
        func `resent blocks keep Resent-Reply-To as trace information, and a Received may lack its date`() throws {
            let message = try read(
                """
                Return-Path: <>\r
                Received: from a.example by b.example\r
                X-Scan: clean\r
                Resent-From: r@example.com\r
                Resent-Reply-To: back@example.com\r
                Resent-Bcc:\r
                Resent-Date: Thu, 1 Jan 1970 00:00:00 +0000\r
                From: a@example.com\r
                Date: Thu, 1 Jan 1970 00:00:00 +0000\r
                \r

                """
            )
            guard message.blocks.count == 2, case .trace(let trace) = message.blocks[0],
                case .resent(let resent) = message.blocks[1]
            else {
                Issue.record("blocks")
                return
            }
            #expect(trace.returnPath == .empty)
            #expect(trace.received.first?.date == nil)
            #expect(trace.additionalHeaders.map(\.name.rawValue) == ["X-Scan"])
            #expect(resent.replyTo?.description == "back@example.com")
            #expect(resent.destination.bcc?.addresses == [])
            #expect(IETF.RFC.`5322`.Message.Reply(answering: [message]).to?.description == "a@example.com")
            try same(message)
        }

        @Test(
            .tags(.`section 3.6`, .`rule fields`, .`section 3.6.1`, .`rule orig-date`),
            arguments: [
                ("From: a@example.com\r\nno colon here\r\n", "colon"),
                ("From: a@example.com\r\nSubject: Caf\u{E9}\r\n", "Subject"),
                ("From: not an address\r\nDate: Thu, 1 Jan 1970 00:00:00 +0000\r\n", "From"),
                ("From: a@example.com\r\nDate: yesterday\r\n", "Date"),
                ("From: a@example.com\r\n", "no Date"),
                ("Date: Thu, 1 Jan 1970 00:00:00 +0000\r\n", "no From"),
                ("From: a@example.com, b@example.com\r\nDate: Thu, 1 Jan 1970 00:00:00 +0000\r\n", "no Sender"),
                (
                    "Resent-From: a@example.com\r\nFrom: a@example.com\r\nDate: Thu, 1 Jan 1970 00:00:00 +0000\r\n",
                    "no Resent-Date"
                ),
            ]
        )
        func `what does not fit is a typed error and the raw fields stay`(text: String, fault: String) throws {
            let raw = IETF.RFC.`5322`.Message.Raw(bytes(text))
            let error = #expect(throws: IETF.RFC.`5322`.Message.Raw.Error.self) {
                try IETF.RFC.`5322`.Message(reading: raw)
            }
            let found: String =
                switch error {
                case .missingColon: "colon"
                case .invalidName: "name"
                case .nonASCII(let name), .unreadable(let name): name.rawValue
                case .missing(let name): "no \(name.rawValue)"
                case nil: "none"
                }
            #expect(found == fault)
            #expect(raw.fields.flatMap(\.bytes).count == bytes(text).count - 2 * raw.fields.count)
        }

        static let unreadable = [
            ("Return-Path: (a", "Return-Path"), ("Return-Path: Joe <a@x.test>", "Return-Path"),
            ("Return-Path: <", "Return-Path"), ("Return-Path: <>x", "Return-Path"), ("Received: (a", "Received"), ("Received: for <a", "Received"),
            ("Received: from x; yesterday", "Received"), ("Received: \"a", "Received"), ("Received: a.", "Received"), ("Received: for a@", "Received"),
            ("Bcc: (a", "Bcc"), ("Bcc: a", "Bcc"), ("To: a@x.test; b", "To"), ("Cc: a@x.test b", "Cc"),
            ("Message-ID: a", "Message-ID"), ("In-Reply-To: <a", "In-Reply-To"), ("References: (a", "References"),
            ("Reply-To: a", "Reply-To"), ("Keywords: \"a", "Keywords"), ("Sender: g:a@x.test,b@x.test;", "Sender"),
            ("Resent-Date: x", "Resent-Date"), ("Resent-Sender: a", "Resent-Sender"), ("Resent-Cc: a", "Resent-Cc"),
            ("Resent-Date: Thu, 1 Jan 1970 00:00:00 +0000", "no Resent-From"),
        ]

        @Test(arguments: unreadable)
        func `a field that cannot be read is named`(_ field: String, _ name: String) throws {
            let error = #expect(throws: IETF.RFC.`5322`.Message.Raw.Error.self) {
                try read(field + "\r\n" + Self.hello)
            }
            let header = try IETF.RFC.`5322`.Header.Name(name.replacing("no ", with: ""))
            #expect(error == (name.hasPrefix("no ") ? .missing(header) : .unreadable(header)))
        }

        @Test
        func `a return path before a Received joins its trace block, and a second one starts another`() throws {
            let trace = "Received: from a by b; Thu, 1 Jan 1970 00:00:00 +0000\r\n"
            let message = try read(
                "Return-Path: <a@x.test>\r\n" + trace + trace + "Return-Path: <b@x.test>\r\n" + trace + Self.hello
            )
            let traces = message.blocks.map { block -> (String?, Int) in
                guard case .trace(let trace) = block else { return (nil, 0) }
                return (trace.returnPath?.description, trace.received.count)
            }
            #expect(traces.map(\.0) == ["<a@x.test>", "<b@x.test>"])
            #expect(traces.map(\.1) == [2, 1])
            try same(message)
        }

        @Test(.tags(.`section 3.6.7`, .`rule trace`, .`rule return`, .`rule path`, .`rule received`, .`rule received-token`))
        func `a Received names an address without angle brackets`() throws {
            let message = try read("Received: for a@x.test; Thu, 1 Jan 1970 00:00:00 +0000\r\n" + Self.hello)
            guard case .trace(let trace)? = message.blocks.first, let received = trace.received.first,
                case .address(let localPart, let domain)? = received.tokens.last
            else {
                Issue.record("no address")
                return
            }
            #expect(localPart.value == "a")
            #expect(domain.name == "x.test")
            #expect(received.description == "for a@x.test; Thu, 01 Jan 1970 00:00:00 +0000")
            try same(message)
        }

        @Test
        func `reply fields that hold phrases alone are kept as additional headers`() throws {
            let message = try read("In-Reply-To: your letter\r\nReferences: my letter\r\n" + Self.hello)
            #expect(message.inReplyTo == nil)
            #expect(message.references == nil)
            #expect(message.additionalHeaders.map(\.description) == ["In-Reply-To: your letter", "References: my letter"])
        }

        @Test(.tags(.`section 3.6.3`, .`rule to`, .`rule cc`, .`rule bcc`, .`section 4.5.3`, .`rule obs-to`, .`rule obs-cc`, .`rule obs-bcc`))
        func `blind recipients are read and kept`() throws {
            let message = try read("Bcc: a@x.test\r\nBcc: b@x.test\r\n" + Self.hello)
            #expect(message.destination.bcc?.description == "a@x.test, b@x.test")
            try same(message)
        }

        @Test(.tags(.`section 3.6.7`, .`rule trace`, .`rule return`, .`rule path`, .`rule received`, .`rule received-token`))
        func `comments are read in order, and a header after a return path belongs to its trace`() throws {
            let message = try read(
                "Return-Path: <>\r\nX-Scan: clean\r\nReceived: from [192.0.2.1]; Thu, 1 Jan 1970 00:00:00 +0000\r\n"
                    + "Comments: one\r\nComments: two\r\n" + Self.hello
            )
            #expect(message.comments == ["one", "two"])
            guard case .trace(let trace)? = message.blocks.first else {
                Issue.record("no trace block")
                return
            }
            #expect(trace.additionalHeaders.map(\.description) == ["X-Scan: clean"])
            #expect(trace.received.first?.tokens.map(\.description) == ["from", "[192.0.2.1]"])
            guard case .domain? = trace.received.first?.tokens.last else {
                Issue.record("the address literal is no domain")
                return
            }
            guard case .word(.atom)? = trace.received.first?.tokens.first else {
                Issue.record("from is no word")
                return
            }
            try same(message)
        }

        static let resent = [
            ("Resent-Date: Thu, 1 Jan 1970 00:00:00 +0000", 2), ("Resent-From: c@x.test", 2),
            ("Resent-Sender: c@x.test", 2), ("Resent-To: c@x.test", 2), ("Resent-Cc: c@x.test", 2),
            ("Resent-Bcc: c@x.test", 2), ("Resent-Message-ID: <2@x.test>", 2), ("Resent-Reply-To: c@x.test", 1),
        ]

        @Test(
            .tags(.`section 3.6.6`, .`rule resent-date`, .`rule resent-from`, .`rule resent-sender`, .`rule resent-to`, .`rule resent-cc`, .`rule resent-msg-id`, .`rule resent-bcc`),
            arguments: resent
        )
        func `a repeated resent field starts another block, once the open one is complete`(
            _ field: String,
            _ count: Int
        ) throws {
            let block = """
                Resent-Date: Thu, 1 Jan 1970 00:00:00 +0000\r
                Resent-From: a@x.test\r
                Resent-Sender: b@x.test\r
                Resent-To: b@x.test\r
                Resent-Cc: b@x.test\r
                Resent-Bcc: b@x.test\r
                Resent-Message-ID: <1@x.test>\r

                """
            let rest = """
                Resent-Date: Thu, 1 Jan 1970 00:00:00 +0000\r
                Resent-From: a@x.test\r

                """
            let lines = rest.split(separator: "\r\n").map { $0 + "\r\n" }
            let missing = lines.filter { !$0.hasPrefix(field.prefix { $0 != ":" }) }.joined()
            let message = try read(block + field + "\r\n" + (count == 2 ? missing : "") + Self.hello)
            #expect(message.blocks.count == count)
            guard case .resent(let first)? = message.blocks.first else {
                Issue.record("no resent block")
                return
            }
            #expect(first.originator.sender?.description == "b@x.test")
            #expect(first.destination.cc?.description == "b@x.test")
            #expect(first.destination.to?.description == "b@x.test")
            try same(message)
        }

        @Test(.tags(.`rule resent-bcc`))
        func `an incomplete resent block takes another recipient field`() throws {
            let message = try read(
                "Resent-To: a@x.test\r\nResent-To: b@x.test\r\nResent-Cc: a@x.test\r\nResent-Cc: b@x.test\r\n"
                    + "Resent-Bcc: a@x.test\r\nResent-Bcc: b@x.test\r\nResent-From: a@x.test\r\n"
                    + "Resent-Date: Thu, 1 Jan 1970 00:00:00 +0000\r\n" + Self.hello
            )
            guard message.blocks.count == 1, case .resent(let resent)? = message.blocks.first else {
                Issue.record("blocks")
                return
            }
            #expect(resent.destination.to?.description == "a@x.test, b@x.test")
            #expect(resent.destination.cc?.description == "a@x.test, b@x.test")
            #expect(resent.destination.bcc?.description == "a@x.test, b@x.test")
        }

        private static let hello = """
            From: John Doe <jdoe@machine.example>\r
            To: Mary Smith <mary@example.net>\r
            Subject: Saying Hello\r
            Date: Fri, 21 Nov 1997 09:55:06 -0600\r
            Message-ID: <1234@local.machine.example>\r
            \r
            This is a message just to say hello.\r
            So, "Hello".
            """

        private func bytes(_ text: String) -> [Byte] {
            [Byte](utf8: text)
        }

        private func read(_ text: String) throws -> IETF.RFC.`5322`.Message {
            try .init(ascii: bytes(text))
        }

        private func same(_ message: IETF.RFC.`5322`.Message) throws {
            var written: [Byte] = []
            IETF.RFC.`5322`.Message.serialize(message, into: &written)
            #expect(try IETF.RFC.`5322`.Message(ascii: written) == message)
        }
    }
#endif
