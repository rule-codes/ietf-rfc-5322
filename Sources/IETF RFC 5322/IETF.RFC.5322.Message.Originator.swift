extension IETF.RFC.`5322`.Message {

    @frozen public struct Originator: Hashable, Sendable {

        public let from: IETF.RFC.`5322`.Address.List

        public let sender: IETF.RFC.`5322`.Address?

        public init(
            from: IETF.RFC.`5322`.Address.List,
            sender: IETF.RFC.`5322`.Address? = nil
        ) throws(Error) {
            guard !from.addresses.isEmpty else { throw .emptyFrom }
            if case .group(let group)? = sender, group.mailboxes.count > 1 { throw .senderNamesSeveral }
            if sender == nil, from.addresses.lazy.flatMap({ $0.mailboxes }).count > 1 { throw .missingSender }
            self.from = from
            self.sender = sender
        }
    }
}
