import Byte

extension IETF.RFC.`5322`.Message {

    struct Reading {
        var from: IETF.RFC.`5322`.Address.List?
        var sender: IETF.RFC.`5322`.Address?
        var replyTo: IETF.RFC.`5322`.Address.List?
        var to: [IETF.RFC.`5322`.Address] = []
        var cc: [IETF.RFC.`5322`.Address] = []
        var bcc: [IETF.RFC.`5322`.Address]?
        var date: IETF.RFC.`5322`.DateTime?
        var subject: String?
        var messageId: IETF.RFC.`5322`.Message.ID?
        var inReplyTo: IETF.RFC.`5322`.Message.ID.List?
        var references: IETF.RFC.`5322`.Message.ID.List?
        var comments: [String] = []
        var keywords: [IETF.RFC.`5322`.Phrase.List] = []
        var additionalHeaders: IETF.RFC.`5322`.Headers = []
        var blocks: [Draft] = []
        var hasBcc = false
        private var isInTrace = false
    }
}

extension IETF.RFC.`5322`.Message.Reading {

    mutating func take(_ header: IETF.RFC.`5322`.Header) throws(IETF.RFC.`5322`.Message.Raw.Error) {
        let name = header.name
        guard IETF.RFC.`5322`.Message.definedFields.contains(name) else {
            keep(header)
            return
        }
        isInTrace = name == .returnPath || name == .received
        switch name {
        case .returnPath: try takeReturnPath(header)
        case .received: try takeReceived(header)

        case .resentDate, .resentFrom, .resentSender, .resentTo, .resentCc, .resentBcc, .resentMessageId, .resentReplyTo:
            try takeResent(header)

        case .to: to += try Self.addresses(header)
        case .cc: cc += try Self.addresses(header)

        case .bcc:
            hasBcc = true
            bcc = (bcc ?? []) + (try Self.blind(header))

        case .comments: comments.append(header.value.text)
        case .keywords: keywords.append(try Self.phrases(header))
        default: try takeSingle(header)
        }
    }

    private mutating func keep(_ header: IETF.RFC.`5322`.Header) {
        guard isInTrace, case .trace(var trace)? = blocks.last else {
            additionalHeaders.append(header)
            return
        }
        trace.additionalHeaders.append(header)
        blocks.removeLast()
        blocks.append(.trace(trace))
    }

    private mutating func takeSingle(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) {
        switch header.name {
        case .from where from == nil: from = .init(try Self.addresses(header))
        case .sender where sender == nil: sender = try Self.address(header)
        case .replyTo where replyTo == nil: replyTo = .init(try Self.addresses(header))
        case .date where date == nil: date = try Self.date(header)
        case .subject where subject == nil: subject = header.value.text
        case .messageId where messageId == nil: messageId = try Self.identifier(header)

        case .inReplyTo where inReplyTo == nil:
            inReplyTo = try Self.identifiers(header)
            if inReplyTo == nil { additionalHeaders.append(header) }

        case .references where references == nil:
            references = try Self.identifiers(header)
            if references == nil { additionalHeaders.append(header) }

        default: additionalHeaders.append(header)
        }
    }

    private mutating func takeReturnPath(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) {
        let path = try Self.path(header)
        if case .trace(var trace)? = blocks.last, trace.returnPath == nil, trace.received.isEmpty {
            trace.returnPath = path
            blocks.removeLast()
            blocks.append(.trace(trace))
        } else {
            blocks.append(.trace(.init(returnPath: path)))
        }
    }

    private mutating func takeReceived(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) {
        var input = Self.bytes(header)
        let received = try IETF.RFC.`5322`.Message.Received.read(&input)
        if case .trace(var trace)? = blocks.last {
            trace.received.append(received)
            blocks.removeLast()
            blocks.append(.trace(trace))
        } else {
            blocks.append(.trace(.init(received: [received])))
        }
    }

    private mutating func takeResent(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) {
        var resent: Draft.Resent
        if case .resent(let open)? = blocks.last, !open.isEnded(by: header.name) {
            resent = open
            blocks.removeLast()
        } else {
            resent = .init()
        }
        switch header.name {
        case .resentDate: resent.date = try Self.date(header)
        case .resentFrom: resent.from = .init(try Self.addresses(header))
        case .resentSender: resent.sender = try Self.address(header)
        case .resentTo: resent.to += try Self.addresses(header)
        case .resentCc: resent.cc += try Self.addresses(header)

        case .resentBcc:
            hasBcc = true
            resent.bcc = (resent.bcc ?? []) + (try Self.blind(header))

        case .resentMessageId: resent.messageId = try Self.identifier(header)
        default: resent.replyTo += try Self.addresses(header)
        }
        blocks.append(.resent(resent))
    }
}
