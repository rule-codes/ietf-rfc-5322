extension IETF.RFC.`5322`.Message {

    typealias Fields = [(name: IETF.RFC.`5322`.Header.Name, body: String, isGenerable: Bool)]

    var fields: Fields {
        fields(bcc: bccCopy)
    }

    func fields(bcc: Bcc) -> Fields {
        var fields: Fields = []
        for block in blocks {
            switch block {
            case .trace(let trace): Self.append(trace, to: &fields)
            case .resent(let resent): Self.append(resent, bcc: bcc, to: &fields)
            }
        }
        Self.append(originator.from, as: .from, to: &fields)
        Self.append(originator.sender, as: .sender, to: &fields)
        Self.append(destination.to, as: .to, to: &fields)
        Self.append(destination.cc, as: .cc, to: &fields)
        Self.append(blind: destination.bcc, as: .bcc, bcc: bcc, to: &fields)
        Self.append(replyTo, as: .replyTo, to: &fields)
        if let subject {
            fields.append((.subject, IETF.RFC.`5322`.Token.generable(subject), true))
        }
        fields.append((.date, date.description, date.isGenerable))
        Self.append(messageId, as: .messageId, to: &fields)
        Self.append(inReplyTo, as: .inReplyTo, to: &fields)
        Self.append(references, as: .references, to: &fields)
        for comment in comments {
            fields.append((.comments, IETF.RFC.`5322`.Token.generable(comment), true))
        }
        for list in keywords {
            fields.append((.keywords, list.description, list.phrases.allSatisfy({ $0.isGenerable })))
        }
        Self.append(additionalHeaders, to: &fields)
        return fields
    }

    private static func append(_ trace: Trace, to fields: inout Fields) {
        if let path = trace.returnPath {
            fields.append((.returnPath, path.description, path.isGenerable))
        }
        for received in trace.received {
            fields.append((.received, received.description, received.isGenerable))
        }
        append(trace.additionalHeaders, to: &fields)
    }

    private static func append(_ resent: Resent, bcc: Bcc, to fields: inout Fields) {
        append(resent.originator.from, as: .resentFrom, to: &fields)
        append(resent.originator.sender, as: .resentSender, to: &fields)
        append(resent.destination.to, as: .resentTo, to: &fields)
        append(resent.destination.cc, as: .resentCc, to: &fields)
        append(blind: resent.destination.bcc, as: .resentBcc, bcc: bcc, to: &fields)
        fields.append((.resentDate, resent.date.description, resent.date.isGenerable))
        append(resent.messageId, as: .resentMessageId, to: &fields)
        if let replyTo = resent.replyTo {
            fields.append((.resentReplyTo, replyTo.description, replyTo.isGenerable))
        }
    }

    private static func append(_ headers: IETF.RFC.`5322`.Headers, to fields: inout Fields) {
        for header in headers {
            fields.append((header.name, header.value.description, header.value.isGenerable))
        }
    }

    private static func append(
        _ list: IETF.RFC.`5322`.Address.List?,
        as name: IETF.RFC.`5322`.Header.Name,
        to fields: inout Fields
    ) {
        guard let list else { return }
        fields.append((name, list.description, list.addresses.allSatisfy({ $0.isGenerable })))
    }

    private static func append(
        blind list: IETF.RFC.`5322`.Address.List?,
        as name: IETF.RFC.`5322`.Header.Name,
        bcc: Bcc,
        to fields: inout Fields
    ) {
        guard let list else { return }
        switch bcc {
        case .removed: return
        case .kept: append(list, as: name, to: &fields)
        case .emptied: fields.append((name, "", true))
        }
    }

    private static func append(
        _ address: IETF.RFC.`5322`.Address?,
        as name: IETF.RFC.`5322`.Header.Name,
        to fields: inout Fields
    ) {
        guard let address else { return }
        fields.append((name, address.description, address.isGenerable))
    }

    private static func append(
        _ id: IETF.RFC.`5322`.Message.ID?,
        as name: IETF.RFC.`5322`.Header.Name,
        to fields: inout Fields
    ) {
        guard let id else { return }
        fields.append((name, id.description, id.isGenerable))
    }

    private static func append(
        _ list: IETF.RFC.`5322`.Message.ID.List?,
        as name: IETF.RFC.`5322`.Header.Name,
        to fields: inout Fields
    ) {
        guard let list else { return }
        fields.append((name, list.description, list.isGenerable))
    }
}
