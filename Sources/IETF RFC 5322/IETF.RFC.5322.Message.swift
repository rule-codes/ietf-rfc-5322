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
            if let header = additionalHeaders.first(where: { !$0.value.isGenerable }) {
                throw Error.ungenerableHeader(header.name)
            }
            if !from.isGenerable { throw Error.ungenerableHeader(.from) }
            if !to.allSatisfy(\.isGenerable) { throw Error.ungenerableHeader(.to) }
            if let cc, !cc.allSatisfy(\.isGenerable) { throw Error.ungenerableHeader(.cc) }
            if let bcc, !bcc.allSatisfy(\.isGenerable) { throw Error.ungenerableHeader(.bcc) }
            if let replyTo, !replyTo.isGenerable { throw Error.ungenerableHeader(.replyTo) }
            if !messageId.isGenerable { throw Error.ungenerableHeader(.messageId) }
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
            for field in fields where IETF.RFC.`5322`.Header.line(named: field.name.description, field.body) == nil {
                throw Error.lineTooLong(field.name)
            }
        }
    }
}

extension IETF.RFC.`5322`.Message {

    public static var statedFields: Swift::Set<IETF.RFC.`5322`.Header.Name> {
        [.from, .to, .cc, .bcc, .replyTo, .date, .subject, .messageId]
    }
}

extension IETF.RFC.`5322`.Message {

    var fields: [(name: IETF.RFC.`5322`.Header.Name, body: String)] {
        var fields: [(name: IETF.RFC.`5322`.Header.Name, body: String)] = []
        fields.reserveCapacity(7 + additionalHeaders.count)
        fields.append((.from, from.description))
        fields.append((.to, Self.list(to)))
        if let cc, !cc.isEmpty {
            fields.append((.cc, Self.list(cc)))
        }
        fields.append((.subject, subject))
        fields.append((.date, date.description))
        fields.append((.messageId, messageId.description))
        if let replyTo {
            fields.append((.replyTo, replyTo.description))
        }
        for header in additionalHeaders {
            fields.append((header.name, header.value.description))
        }
        return fields
    }

    private static func list(_ mailboxes: [IETF.RFC.`5322`.Mailbox]) -> String {
        mailboxes.map(\.description).joined(separator: ", ")
    }
}
