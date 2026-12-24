extension IETF.RFC.`5322`.Message.Received {

    @frozen public enum Token: Hashable, Sendable {

        case word(IETF.RFC.`5322`.Word)

        case angle(localPart: IETF.RFC.`5322`.Mailbox.LocalPart, domain: IETF.RFC.`5322`.Domain)

        case address(localPart: IETF.RFC.`5322`.Mailbox.LocalPart, domain: IETF.RFC.`5322`.Domain)

        case domain(IETF.RFC.`5322`.Domain)
    }
}

extension IETF.RFC.`5322`.Message.Received.Token: CustomStringConvertible {

    public var description: String {
        switch self {
        case .word(let word): word.description
        case .angle(let localPart, let domain): "<\(localPart)@\(domain.name)>"
        case .address(let localPart, let domain): "\(localPart)@\(domain.name)"
        case .domain(let domain): domain.name
        }
    }
}

extension IETF.RFC.`5322`.Message.Received.Token {

    public var isGenerable: Bool {
        switch self {
        case .word(let word): IETF.RFC.`5322`.Token.isGenerable(word.text)
        case .angle(let localPart, let domain), .address(let localPart, let domain): localPart.isGenerable && domain.isGenerable
        case .domain(let domain): domain.isGenerable
        }
    }
}
