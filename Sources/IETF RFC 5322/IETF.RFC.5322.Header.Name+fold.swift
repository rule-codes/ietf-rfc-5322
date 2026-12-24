extension IETF.RFC.`5322`.Header.Name {

    var foldingSeparator: UInt8? {
        switch self {
        case .from, .sender, .to, .cc, .bcc, .replyTo, .messageId, .inReplyTo, .references,
            .keywords, .returnPath, .resentFrom, .resentSender, .resentTo, .resentCc, .resentBcc,
            .resentMessageId, .resentReplyTo:
            0x2C

        case .received:
            0x3B

        default:
            nil
        }
    }
}
