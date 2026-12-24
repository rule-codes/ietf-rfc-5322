extension IETF.RFC.`5322`.Message {

    @frozen public struct Resent: Hashable, Sendable {

        public let date: IETF.RFC.`5322`.DateTime

        public let originator: Originator

        public let destination: Destination

        public let messageId: IETF.RFC.`5322`.Message.ID?

        public init(
            date: IETF.RFC.`5322`.DateTime,
            originator: Originator,
            destination: Destination = Destination(),
            messageId: IETF.RFC.`5322`.Message.ID? = nil
        ) {
            self.date = date
            self.originator = originator
            self.destination = destination
            self.messageId = messageId
        }
    }
}
