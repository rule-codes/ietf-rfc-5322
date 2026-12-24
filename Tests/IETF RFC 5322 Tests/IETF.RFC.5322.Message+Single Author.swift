import Byte
import IETF_RFC_5322

extension IETF.RFC.`5322`.Message {

    init(
        from: IETF.RFC.`5322`.Mailbox,
        to: [IETF.RFC.`5322`.Mailbox],
        cc: [IETF.RFC.`5322`.Mailbox]? = nil,
        bcc: [IETF.RFC.`5322`.Mailbox]? = nil,
        replyTo: IETF.RFC.`5322`.Mailbox? = nil,
        date: IETF.RFC.`5322`.DateTime,
        subject: String,
        messageId: IETF.RFC.`5322`.Message.ID,
        body: [Byte],
        additionalHeaders: IETF.RFC.`5322`.Headers = []
    ) throws {
        try self.init(
            originator: Originator(from: .init([.mailbox(from)])),
            replyTo: replyTo.map { .init([.mailbox($0)]) },
            destination: Destination(
                to: .init(to.map { .mailbox($0) }),
                cc: cc.map { .init($0.map { .mailbox($0) }) },
                bcc: bcc.map { .init($0.map { .mailbox($0) }) }
            ),
            date: date,
            subject: subject,
            messageId: messageId,
            additionalHeaders: additionalHeaders,
            body: body
        )
    }
}
