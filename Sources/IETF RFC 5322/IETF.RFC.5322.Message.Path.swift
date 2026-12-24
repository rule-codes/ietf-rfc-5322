extension IETF.RFC.`5322`.Message {

    @frozen public enum Path: Hashable, Sendable {

        case empty

        case address(localPart: IETF.RFC.`5322`.Mailbox.LocalPart, domain: IETF.RFC.`5322`.Domain)
    }
}

extension IETF.RFC.`5322`.Message.Path: CustomStringConvertible {

    public var description: String {
        switch self {
        case .empty: "<>"
        case .address(let localPart, let domain): "<\(localPart)@\(domain.name)>"
        }
    }
}

extension IETF.RFC.`5322`.Message.Path {

    public var isGenerable: Bool {
        switch self {
        case .empty: true
        case .address(let localPart, let domain): localPart.isGenerable && domain.isGenerable
        }
    }
}
