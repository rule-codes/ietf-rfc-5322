extension IETF.RFC.`5322` {

    @frozen public enum Error: Swift::Error, Equatable {

        case dateTime(DateTime.Error)

        case mailbox(Mailbox.Error)

        case invalidFormat(String)

        case invalidFieldName(String, reason: String)
    }
}

extension IETF.RFC.`5322`.Error: CustomStringConvertible {
    public var description: String {
        var text = ""
        text.reserveCapacity(64)
        switch self {
        case .dateTime(let error):
            text += "DateTime error: "
            error.write(to: &text)

        case .mailbox(let error):
            text += "Email address error: "
            error.write(to: &text)

        case .invalidFormat(let message):
            text += "Invalid format: "
            text += message

        case .invalidFieldName(let name, let reason):
            text += "Invalid field name '"
            text += name
            text += "': "
            text += reason
        }
        return text
    }
}

extension IETF.RFC.`5322`.Error: Swift.Hashable {}
