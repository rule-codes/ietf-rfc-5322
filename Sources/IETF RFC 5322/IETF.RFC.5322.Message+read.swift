public import Byte

extension IETF.RFC.`5322`.Message {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Raw.Error) where Bytes.Element == Byte {
        try self.init(reading: Raw(bytes))
    }

    public init(reading raw: Raw) throws(Raw.Error) {
        var reading = Reading()
        for field in raw.fields {
            try reading.take(try field.header())
        }
        try self.init(reading, body: raw.body)
    }

    private init(_ reading: Reading, body: [Byte]?) throws(Raw.Error) {
        guard let from = reading.from else { throw .missing(.from) }
        guard let date = reading.date else { throw .missing(.date) }
        var blocks: [Block] = []
        blocks.reserveCapacity(reading.blocks.count)
        for draft in reading.blocks {
            blocks.append(try draft.block())
        }
        self.originator = try Reading.originator(from: from, sender: reading.sender, as: .sender)
        self.destination = try Reading.destination(to: reading.to, cc: reading.cc, bcc: reading.bcc)
        self.replyTo = reading.replyTo
        self.date = date
        self.subject = reading.subject
        self.messageId = reading.messageId
        self.inReplyTo = reading.inReplyTo
        self.references = reading.references
        self.comments = reading.comments
        self.keywords = reading.keywords
        self.additionalHeaders = reading.additionalHeaders
        self.blocks = blocks
        self.bccCopy = reading.hasBcc ? .kept : .removed
        self.body = body ?? []
        self.hasBody = body != nil
    }
}
