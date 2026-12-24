public import Byte

extension IETF.RFC.`5322` {

    @frozen public struct Message: Hashable, Sendable {

        public let originator: Originator

        public let replyTo: Address.List?

        public let destination: Destination

        public let date: IETF.RFC.`5322`.DateTime

        public let subject: String?

        public let messageId: Message.ID?

        public let inReplyTo: Message.ID.List?

        public let references: Message.ID.List?

        public let comments: [String]

        public let keywords: [Phrase.List]

        public let additionalHeaders: Headers

        public let blocks: [Block]

        public var bccCopy: Bcc

        public let body: [Byte]

        public let hasBody: Bool

        public init(
            originator: Originator,
            replyTo: Address.List? = nil,
            destination: Destination = Destination(),
            date: IETF.RFC.`5322`.DateTime,
            subject: String? = nil,
            messageId: Message.ID? = nil,
            inReplyTo: Message.ID.List? = nil,
            references: Message.ID.List? = nil,
            comments: [String] = [],
            keywords: [Phrase.List] = [],
            additionalHeaders: Headers = [],
            blocks: [Block] = [],
            bccCopy: Bcc = .removed,
            body: [Byte] = []
        ) throws(Error) {
            self.originator = originator
            self.replyTo = replyTo
            self.destination = destination
            self.date = date
            self.subject = subject
            self.messageId = messageId
            self.inReplyTo = inReplyTo
            self.references = references
            self.comments = comments
            self.keywords = keywords
            self.additionalHeaders = additionalHeaders
            self.blocks = blocks
            self.bccCopy = bccCopy
            self.body = body
            self.hasBody = true
            try validate()
        }
    }
}

extension IETF.RFC.`5322`.Message {

    public static var definedFields: Swift::Set<IETF.RFC.`5322`.Header.Name> {
        [
            .returnPath, .received,
            .resentDate, .resentFrom, .resentSender, .resentTo, .resentCc, .resentBcc, .resentMessageId, .resentReplyTo,
            .date, .from, .sender, .replyTo, .to, .cc, .bcc,
            .messageId, .inReplyTo, .references, .subject, .comments, .keywords,
        ]
    }
}
