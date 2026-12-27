extension IETF.RFC.`5322`.Message {

    @frozen public struct Received: Hashable, Sendable {

        public let tokens: [Token]

        public let date: IETF.RFC.`5322`.DateTime?

        public init(tokens: [Token], date: IETF.RFC.`5322`.DateTime) {
            self.init(read: tokens, date: date)
        }

        init(read tokens: [Token], date: IETF.RFC.`5322`.DateTime?) {
            self.tokens = tokens
            self.date = date
        }
    }
}

extension IETF.RFC.`5322`.Message.Received: CustomStringConvertible {

    public var description: String {
        let tokens = tokens.lazy.map({ $0.description }).joined(separator: " ")
        guard let date else { return tokens }
        return "\(tokens); \(date)"
    }
}

extension IETF.RFC.`5322`.Message.Received {

    public var isGenerable: Bool {
        tokens.allSatisfy({ $0.isGenerable }) && (date?.isGenerable ?? true)
    }
}
