extension IETF.RFC.`5322`.Message.Reading.Draft {

    struct Resent {
        var date: IETF.RFC.`5322`.DateTime?
        var from: IETF.RFC.`5322`.Address.List?
        var sender: IETF.RFC.`5322`.Address?
        var to: [IETF.RFC.`5322`.Address] = []
        var cc: [IETF.RFC.`5322`.Address] = []
        var bcc: [IETF.RFC.`5322`.Address]?
        var messageId: IETF.RFC.`5322`.Message.ID?
        var replyTo: [IETF.RFC.`5322`.Address] = []
    }
}

extension IETF.RFC.`5322`.Message.Reading.Draft.Resent {

    func isEnded(by name: IETF.RFC.`5322`.Header.Name) -> Bool {
        let isComplete = date != nil && from != nil
        return switch name {
        case .resentDate: date != nil
        case .resentFrom: from != nil
        case .resentSender: sender != nil
        case .resentMessageId: messageId != nil
        case .resentTo: isComplete && !to.isEmpty
        case .resentCc: isComplete && !cc.isEmpty
        case .resentBcc: isComplete && bcc != nil
        default: false
        }
    }

    func value() throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.Resent {
        guard let from else { throw .missing(.resentFrom) }
        guard let date else { throw .missing(.resentDate) }
        return .init(
            read: date,
            originator: try IETF.RFC.`5322`.Message.Reading.originator(from: from, sender: sender, as: .resentSender),
            destination: try IETF.RFC.`5322`.Message.Reading.destination(to: to, cc: cc, bcc: bcc),
            messageId: messageId,
            replyTo: replyTo.isEmpty ? nil : .init(replyTo)
        )
    }
}
