extension IETF.RFC.`5322`.Message {

    @frozen public struct Reply: Hashable, Sendable {

        public let to: IETF.RFC.`5322`.Address.List?

        public let subject: String?

        public let inReplyTo: IETF.RFC.`5322`.Message.ID.List?

        public let references: IETF.RFC.`5322`.Message.ID.List?

        public init(answering parents: [IETF.RFC.`5322`.Message]) {
            self.to = Self.addresses(of: parents)
            self.subject = parents.first?.subject.map(Self.answering(_:))
            self.inReplyTo = Self.list(parents.compactMap({ $0.messageId }))
            self.references = Self.references(of: parents)
        }
    }
}

extension IETF.RFC.`5322`.Message.Reply {

    private static func addresses(of parents: [IETF.RFC.`5322`.Message]) -> IETF.RFC.`5322`.Address.List? {
        var seen: Swift::Set<IETF.RFC.`5322`.Address> = []
        var addresses: [IETF.RFC.`5322`.Address] = []
        for parent in parents {
            for address in (parent.replyTo ?? parent.originator.from).addresses where seen.insert(address).inserted {
                addresses.append(address)
            }
        }
        return addresses.isEmpty ? nil : IETF.RFC.`5322`.Address.List(addresses)
    }

    private static func answering(_ subject: String) -> String {
        var rest = Substring(subject)
        while rest.prefix(3).lowercased() == "re:" {
            rest = rest.dropFirst(3).drop(while: { $0 == " " })
        }
        return "Re: \(rest)"
    }

    private static func references(of parents: [IETF.RFC.`5322`.Message]) -> IETF.RFC.`5322`.Message.ID.List? {
        guard parents.count == 1, let parent = parents.first else { return nil }
        var ids = parent.references?.ids ?? []
        if ids.isEmpty, let answered = parent.inReplyTo?.ids, answered.count == 1 {
            ids = answered
        }
        if let id = parent.messageId {
            ids.append(id)
        }
        return list(ids)
    }

    private static func list(_ ids: [IETF.RFC.`5322`.Message.ID]) -> IETF.RFC.`5322`.Message.ID.List? {
        ids.isEmpty ? nil : IETF.RFC.`5322`.Message.ID.List(ids)
    }
}
