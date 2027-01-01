import Byte
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Message Tests` {

    @Test
    func `a message carries its required fields`() throws {
        let message = try IETF.RFC.`5322`.Message(
            from: IETF.RFC.`5322`.Mailbox("sender@example.com"),
            to: [IETF.RFC.`5322`.Mailbox("recipient@example.com")],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0),
            subject: "Test Message",
            messageId: IETF.RFC.`5322`.Message.ID("<test@example.com>"),
            body: [Byte](utf8: "Hello, World!")
        )
        #expect(message.originator.from.addresses[0].mailboxes[0].address == "sender@example.com")
        #expect(message.destination.to?.addresses.count == 1)
        #expect(message.destination.to?.addresses[0].mailboxes[0].address == "recipient@example.com")
        #expect(message.subject == "Test Message")
        #expect(message.messageId?.description == "<test@example.com>")
        #expect(String(decoding: message.body, as: UTF8.self) == "Hello, World!")
    }

    @Test
    func `a message addresses several recipients`() throws {
        let message = try IETF.RFC.`5322`.Message(
            from: IETF.RFC.`5322`.Mailbox("sender@example.com"),
            to: [
                IETF.RFC.`5322`.Mailbox("alice@example.com"),
                IETF.RFC.`5322`.Mailbox("bob@example.com"),
                IETF.RFC.`5322`.Mailbox("charlie@example.com"),
            ],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0),
            subject: "Group Message",
            messageId: IETF.RFC.`5322`.Message.ID("<group@example.com>"),
            body: [Byte](utf8: "Hello")
        )
        #expect(message.destination.to?.addresses.count == 3)
        #expect(message.destination.to?.addresses[0].mailboxes[0].address == "alice@example.com")
        #expect(message.destination.to?.addresses[1].mailboxes[0].address == "bob@example.com")
        #expect(message.destination.to?.addresses[2].mailboxes[0].address == "charlie@example.com")
    }

    @Test
    func `a message copies cc recipients`() throws {
        let message = try IETF.RFC.`5322`.Message(
            from: IETF.RFC.`5322`.Mailbox("sender@example.com"),
            to: [IETF.RFC.`5322`.Mailbox("primary@example.com")],
            cc: [IETF.RFC.`5322`.Mailbox("cc@example.com")],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0),
            subject: "Test CC",
            messageId: IETF.RFC.`5322`.Message.ID("<cc-test@example.com>"),
            body: [Byte](utf8: "Test")
        )
        #expect(message.destination.cc?.addresses.count == 1)
        #expect(message.destination.cc?.addresses[0].mailboxes[0].address == "cc@example.com")
    }

    @Test
    func `a message blind-copies bcc recipients`() throws {
        let message = try IETF.RFC.`5322`.Message(
            from: IETF.RFC.`5322`.Mailbox("sender@example.com"),
            to: [IETF.RFC.`5322`.Mailbox("primary@example.com")],
            bcc: [IETF.RFC.`5322`.Mailbox("bcc@example.com")],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0),
            subject: "Test BCC",
            messageId: IETF.RFC.`5322`.Message.ID("<bcc-test@example.com>"),
            body: [Byte](utf8: "Test")
        )
        #expect(message.destination.bcc?.addresses.count == 1)
        #expect(message.destination.bcc?.addresses[0].mailboxes[0].address == "bcc@example.com")
    }

    @Test
    func `a message names a reply-to mailbox`() throws {
        let message = try IETF.RFC.`5322`.Message(
            from: IETF.RFC.`5322`.Mailbox("sender@example.com"),
            to: [IETF.RFC.`5322`.Mailbox("recipient@example.com")],
            replyTo: IETF.RFC.`5322`.Mailbox("replyto@example.com"),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0),
            subject: "Test Reply-To",
            messageId: IETF.RFC.`5322`.Message.ID("<reply-test@example.com>"),
            body: [Byte](utf8: "Test")
        )
        #expect(message.replyTo?.addresses[0].mailboxes[0].address == "replyto@example.com")
    }

    @Test
    func `a message carries additional headers`() throws {
        let message = try IETF.RFC.`5322`.Message(
            from: IETF.RFC.`5322`.Mailbox("sender@example.com"),
            to: [IETF.RFC.`5322`.Mailbox("recipient@example.com")],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0),
            subject: "Test Headers",
            messageId: IETF.RFC.`5322`.Message.ID("<headers-test@example.com>"),
            body: [Byte](utf8: "Test"),
            additionalHeaders: [
                IETF.RFC.`5322`.Header(name: .xPriority, value: 1),
                IETF.RFC.`5322`.Header(name: .xMailer, value: .init("Mailer")),
            ]
        )
        #expect(message.additionalHeaders.count == 2)
        #expect(message.additionalHeaders[0].name == .xPriority)
        #expect(message.additionalHeaders[0].value == 1)
        #expect(message.additionalHeaders[1].name == .xMailer)
        #expect(message.additionalHeaders[.xMailer]?.rawValue == "Mailer")
    }

    @Test
    func `a message ID builds from a unique part and the sender's domain`() throws {
        let sender = try IETF.RFC.`5322`.Mailbox("sender@example.com")
        let messageId = try IETF.RFC.`5322`.Message.ID(uniqueId: "test-123", domain: sender.domain)
        #expect(messageId.description == "<test-123@example.com>")
    }

    @Test
    func `a message ID reads from its angle-bracketed text form`() throws {
        let messageId = try IETF.RFC.`5322`.Message.ID("<test-123@example.com>")
        #expect(messageId.description == "<test-123@example.com>")
    }

    @Test
    func `a message ID without an at sign is rejected`() {
        #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
            _ = try IETF.RFC.`5322`.Message.ID("<test-123>")
        }
    }

    @Test
    func `a message ID refuses a unique part with a space, angle bracket or at sign`() throws {
        let domain = try IETF.RFC.`5322`.Mailbox("sender@example.com").domain
        for uniqueId in ["a b", "a<b", "a>b", "a@b", ""] {
            #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
                _ = try IETF.RFC.`5322`.Message.ID(uniqueId: uniqueId, domain: domain)
            }
        }
    }

    @Test(
        .tags(.`section 3.6.8`, .`rule optional-field`),
        arguments: [
            "From", "Sender", "to", "Cc", "Bcc", "Reply-To", "Date", "Subject", "Message-ID", "In-Reply-To", "References",
            "Comments", "Keywords", "Return-Path", "Received", "Resent-From", "Resent-Sender", "Resent-To", "Resent-Cc",
            "Resent-Bcc", "Resent-Reply-To", "Resent-Date", "Resent-Message-ID",
        ]
    )
    func `a field the message states is refused among the additional headers`(name: String) throws {
        let mailbox = try IETF.RFC.`5322`.Mailbox("a@b.com")
        let header = try IETF.RFC.`5322`.Header(name: .init(name), value: .init("x"))

        #expect(throws: IETF.RFC.`5322`.Message.Error.repeatedHeader(header.name)) {
            try IETF.RFC.`5322`.Message(
                from: mailbox,
                to: [mailbox],
                date: .init(secondsSinceEpoch: 0),
                subject: "s",
                messageId: try .init(uniqueId: "1", domain: mailbox.domain),
                body: [],
                additionalHeaders: [header]
            )
        }
    }
}
