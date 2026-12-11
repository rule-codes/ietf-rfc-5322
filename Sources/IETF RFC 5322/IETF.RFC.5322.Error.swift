extension IETF.RFC.`5322` {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case dateTime(DateTime.Error)

        case mailbox(Mailbox.Error)

        case invalidFormat(String)

        case invalidFieldName(String, reason: String)
    }
}

extension IETF.RFC.`5322`.DateTime.Error {

    public var unified: IETF.RFC.`5322`.Error {
        .dateTime(self)
    }
}

extension IETF.RFC.`5322`.Mailbox.Error {

    public var unified: IETF.RFC.`5322`.Error {
        .mailbox(self)
    }
}

extension IETF.RFC.`5322`.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .dateTime(let error):
            return "DateTime error: \(error)"

        case .mailbox(let error):
            return "Email address error: \(error)"

        case .invalidFormat(let message):
            return "Invalid format: \(message)"

        case .invalidFieldName(let name, let reason):
            return "Invalid field name '\(name)': \(reason)"
        }
    }
}
