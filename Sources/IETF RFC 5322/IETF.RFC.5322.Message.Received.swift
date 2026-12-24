extension IETF.RFC.`5322`.Message {

    @frozen public struct Received: Hashable, Sendable {

        public let tokens: [Token]

        public let date: IETF.RFC.`5322`.DateTime

        public init(tokens: [Token], date: IETF.RFC.`5322`.DateTime) {
            self.tokens = tokens
            self.date = date
        }
    }
}

extension IETF.RFC.`5322`.Message.Received: CustomStringConvertible {

    public var description: String {
        "\(tokens.lazy.map(\.description).joined(separator: " ")); \(date)"
    }
}

extension IETF.RFC.`5322`.Message.Received {

    public var isGenerable: Bool {
        tokens.allSatisfy(\.isGenerable)
    }
}
