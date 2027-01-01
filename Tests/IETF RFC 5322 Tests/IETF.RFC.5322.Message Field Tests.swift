import Byte
import IETF_RFC_5322
import Testing

extension `IETF.RFC.5322.Message Tests` {
    @Suite
    struct Fields {

        @Test(.tags(.`section 3.6`, .`rule fields`))
        func `a message with only From, Date and a body has no other field`() throws {
            let message = try IETF.RFC.`5322`.Message(
                originator: .init(from: list("jdoe@machine.example")),
                date: .init(secondsSinceEpoch: 0),
                body: [Byte](utf8: "Hello")
            )
            #expect(message.destination.to == nil)
            #expect(message.messageId == nil)
            #expect(message.subject == nil)
        }

        @Test(.tags(.`section 3.6.2`, .`rule from`, .`rule sender`))
        func `several authors, those of groups counted, need a Sender`() throws {
            #expect(throws: IETF.RFC.`5322`.Message.Originator.Error.missingSender) {
                try IETF.RFC.`5322`.Message.Originator(from: list("ben@example.com,carol@example.com"))
            }
            #expect(throws: IETF.RFC.`5322`.Message.Originator.Error.missingSender) {
                try IETF.RFC.`5322`.Message.Originator(from: list("Partners:ben@example.com,carol@example.com;"))
            }
            #expect(throws: IETF.RFC.`5322`.Message.Originator.Error.senderNamesSeveral) {
                try IETF.RFC.`5322`.Message.Originator(
                    from: list("a@example.com"),
                    sender: .init("Desk:b@example.com,c@example.com;")
                )
            }
            #expect(throws: IETF.RFC.`5322`.Message.Originator.Error.emptyFrom) {
                try IETF.RFC.`5322`.Message.Originator(from: .init([]))
            }
        }

        @Test(.tags(.`section 3.6.3`, .`rule to`, .`rule cc`, .`rule bcc`))
        func `To and Cc name at least one address and Bcc may be empty`() throws {
            #expect(throws: IETF.RFC.`5322`.Message.Destination.Error.emptyTo) {
                try IETF.RFC.`5322`.Message.Destination(to: .init([]))
            }
            #expect(throws: IETF.RFC.`5322`.Message.Destination.Error.emptyCc) {
                try IETF.RFC.`5322`.Message.Destination(to: nil, cc: .init([]))
            }
            #expect(try IETF.RFC.`5322`.Message.Destination(to: nil, bcc: .init([])).bcc?.addresses == [])
        }

        @Test(.tags(.`section 3.6.4`, .`rule message-id`, .`rule in-reply-to`, .`rule references`))
        func `identification and keyword lists that are present are not empty`() throws {
            let originator = try IETF.RFC.`5322`.Message.Originator(from: list("a@example.com"))
            #expect(throws: IETF.RFC.`5322`.Message.Error.emptyField(.references)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: .init(secondsSinceEpoch: 0), references: .init([]))
            }
            #expect(throws: IETF.RFC.`5322`.Message.Error.emptyField(.keywords)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: .init(secondsSinceEpoch: 0), keywords: [.init([])])
            }
        }

        @Test(.tags(.`rule reply-to`))
        func `an empty reply field and a comment with a line break are refused`() throws {
            let originator = try IETF.RFC.`5322`.Message.Originator(from: list("a@example.com"))
            let date = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0)
            #expect(throws: IETF.RFC.`5322`.Message.Error.emptyField(.replyTo)) {
                try IETF.RFC.`5322`.Message(originator: originator, replyTo: .init([]), date: date)
            }
            #expect(throws: IETF.RFC.`5322`.Message.Error.emptyField(.inReplyTo)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: date, inReplyTo: .init([]))
            }
            let reason = "must not contain a bare CR or LF (RFC 5322 header-injection guard)"
            #expect(throws: IETF.RFC.`5322`.Message.Error.invalidText(.comments, reason: reason)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: date, comments: ["a", "b\nc"])
            }
        }

        @Test(.tags(.`section 3.6`, .`rule fields`))
        func `the limits of the field table hold for additional headers`() throws {
            let originator = try IETF.RFC.`5322`.Message.Originator(from: list("a@example.com"))
            let sender = try IETF.RFC.`5322`.Header(name: .sender, value: .init("b@example.com"))
            #expect(throws: IETF.RFC.`5322`.Message.Error.repeatedHeader(.sender)) {
                try IETF.RFC.`5322`.Message(
                    originator: originator,
                    date: .init(secondsSinceEpoch: 0),
                    additionalHeaders: [sender, sender]
                )
            }
            let trace = try IETF.RFC.`5322`.Message.Trace(
                received: [.init(tokens: [], date: .init(secondsSinceEpoch: 0))],
                additionalHeaders: [sender]
            )
            #expect(throws: IETF.RFC.`5322`.Message.Error.repeatedHeader(.sender)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: .init(secondsSinceEpoch: 0), blocks: [.trace(trace)])
            }
        }

        @Test(.tags(.`section 3.6.7`, .`rule trace`, .`rule return`, .`rule path`, .`rule received`, .`rule received-token`))
        func `a trace block has a Received field`() {
            #expect(throws: IETF.RFC.`5322`.Message.Trace.Error.emptyReceived) {
                try IETF.RFC.`5322`.Message.Trace(received: [])
            }
        }

        @Test(
            .tags(.`section 2.1.1`, .`section 2.3`, .`rule text`, .`rule body`, .`section 3.5`, .`rule message`),
            arguments: [
                ("a\rb", IETF.RFC.`5322`.Message.Error.bareLineBreakInBody),
                ("a\nb", .bareLineBreakInBody),
                ("a\r", .bareLineBreakInBody),
                ("a\n\r", .bareLineBreakInBody),
                ("a\u{0}b", .nullInBody),
                (String(repeating: "a", count: 999), .bodyLineTooLong),
            ]
        )
        func `a body that the grammar refuses is refused`(body: String, error: IETF.RFC.`5322`.Message.Error) {
            #expect(throws: error) {
                try message(body: body)
            }
        }

        @Test(.tags(.`section 2.1.1`, .`section 2.3`, .`rule text`, .`rule body`))
        func `a body of 998-octet lines and octets above 127 is held`() throws {
            let line = String(repeating: "a", count: 998)
            #expect(try message(body: "\(line)\r\n\(line)\r\n").body.count == 2000)
            #expect(try message(body: "Café\r\n").body.count == 7)
        }

        @Test(.tags(.`section 3.6.4`, .`rule message-id`, .`rule in-reply-to`, .`rule references`))
        func `a reply takes References from the parent's References, else its single In-Reply-To`() throws {
            let one = try IETF.RFC.`5322`.Message.ID("<1@x.test>")
            let two = try IETF.RFC.`5322`.Message.ID("<2@x.test>")
            let three = try IETF.RFC.`5322`.Message.ID("<3@x.test>")
            #expect(reply(to: try parent(id: three, inReplyTo: [two], references: [one, two])).references?.ids == [one, two, three])
            #expect(reply(to: try parent(id: three, inReplyTo: [two])).references?.ids == [two, three])
            #expect(reply(to: try parent(id: three, inReplyTo: [one, two])).references?.ids == [three])
            #expect(reply(to: try parent()).references == nil)
            #expect(reply(to: try parent()).inReplyTo == nil)

            let both = IETF.RFC.`5322`.Message.Reply(answering: [try parent(id: one), try parent(id: two)])
            #expect(both.inReplyTo?.ids == [one, two])
            #expect(both.references == nil)
        }

        @Test(
            .tags(
                .`section 3.6.3`,
                .`rule to`,
                .`rule cc`,
                .`rule bcc`,
                .`section 3.6.5`,
                .`rule subject`,
                .`rule comments`,
                .`rule keywords`,
                .`section 3.6.6`,
                .`rule resent-date`,
                .`rule resent-from`,
                .`rule resent-sender`,
                .`rule resent-to`,
                .`rule resent-cc`,
                .`rule resent-msg-id`,
                .`section 5`
            )
        )
        func `a reply answers with one Re, never to Bcc recipients or resenders`() throws {
            let parent = try IETF.RFC.`5322`.Message(
                originator: .init(from: list("a@example.com")),
                destination: .init(to: list("b@example.com"), bcc: list("hidden@example.com")),
                date: .init(secondsSinceEpoch: 0),
                subject: "re: Re: Hello",
                blocks: [
                    .resent(
                        .init(date: .init(secondsSinceEpoch: 0), originator: try .init(from: list("resender@example.com")))
                    )
                ]
            )
            let reply = reply(to: parent)
            #expect(reply.subject == "Re: Hello")
            #expect(reply.to?.description == "a@example.com")
        }

        @Test
        func `a reply to no message has no recipient and no subject`() {
            let reply = IETF.RFC.`5322`.Message.Reply(answering: [])
            #expect(reply.to == nil)
            #expect(reply.subject == nil)
            #expect(reply.inReplyTo == nil)
            #expect(reply.references == nil)
        }

        @Test
        func `the field names of section 3 are defined`() {
            let names: [IETF.RFC.`5322`.Header.Name] = [
                .resentSender, .resentCc, .resentBcc, .resentReplyTo, .comments, .keywords,
            ]
            #expect(names.allSatisfy(IETF.RFC.`5322`.Message.definedFields.contains))
        }

        private func list(_ text: String) throws -> IETF.RFC.`5322`.Address.List {
            try .init(text)
        }

        private func message(body: String) throws -> IETF.RFC.`5322`.Message {
            try .init(
                originator: .init(from: list("a@example.com")),
                date: .init(secondsSinceEpoch: 0),
                body: [Byte](utf8: body)
            )
        }

        private func parent(
            id: IETF.RFC.`5322`.Message.ID? = nil,
            inReplyTo: [IETF.RFC.`5322`.Message.ID]? = nil,
            references: [IETF.RFC.`5322`.Message.ID]? = nil
        ) throws -> IETF.RFC.`5322`.Message {
            try .init(
                originator: .init(from: list("a@example.com")),
                date: .init(secondsSinceEpoch: 0),
                messageId: id,
                inReplyTo: inReplyTo.map { .init($0) },
                references: references.map { .init($0) }
            )
        }

        private func reply(to parent: IETF.RFC.`5322`.Message) -> IETF.RFC.`5322`.Message.Reply {
            .init(answering: [parent])
        }
    }
}
