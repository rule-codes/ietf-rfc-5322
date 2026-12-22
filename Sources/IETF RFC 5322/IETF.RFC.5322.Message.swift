public import Byte

extension IETF.RFC.`5322` {

    @frozen public struct Message: Hashable, Sendable {

        public let from: Mailbox

        public let to: [Mailbox]

        public let cc: [Mailbox]?

        public let bcc: [Mailbox]?

        public let replyTo: Mailbox?

        public let subject: String

        public let date: IETF.RFC.`5322`.DateTime

        public let messageId: Message.ID

        public let body: [Byte]

        public let additionalHeaders: Headers

        public init(
            from: Mailbox,
            to: [Mailbox],
            cc: [Mailbox]? = nil,
            bcc: [Mailbox]? = nil,
            replyTo: Mailbox? = nil,
            date: IETF.RFC.`5322`.DateTime,
            subject: String,
            messageId: Message.ID,
            body: [Byte],
            additionalHeaders: Headers = []
        ) throws(Error) {
            if let reason = subject.rfc5322FieldBodyInjectionReason {
                throw Error.invalidSubject(subject, reason: reason)
            }
            if let header = additionalHeaders.first(where: { Self.statedFields.contains($0.name) }) {
                throw Error.repeatedHeader(header.name)
            }
            self.from = from
            self.to = to
            self.cc = cc
            self.bcc = bcc
            self.replyTo = replyTo
            self.date = date
            self.subject = subject
            self.messageId = messageId
            self.body = body
            self.additionalHeaders = additionalHeaders
        }
    }
}

extension IETF.RFC.`5322`.Message {

    public static var statedFields: Swift::Set<IETF.RFC.`5322`.Header.Name> {
        [.from, .to, .cc, .bcc, .replyTo, .date, .subject, .messageId]
    }
}
