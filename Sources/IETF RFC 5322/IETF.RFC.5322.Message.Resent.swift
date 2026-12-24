extension IETF.RFC.`5322`.Message {

    @frozen public struct Resent: Hashable, Sendable {

        public let date: IETF.RFC.`5322`.DateTime

        public let originator: Originator

        public let destination: Destination

        public let messageId: IETF.RFC.`5322`.Message.ID?

        public let replyTo: IETF.RFC.`5322`.Address.List?

        public init(
            date: IETF.RFC.`5322`.DateTime,
            originator: Originator,
            destination: Destination = Destination(),
            messageId: IETF.RFC.`5322`.Message.ID? = nil
        ) {
            self.init(read: date, originator: originator, destination: destination, messageId: messageId, replyTo: nil)
        }

        init(
            read date: IETF.RFC.`5322`.DateTime,
            originator: Originator,
            destination: Destination,
            messageId: IETF.RFC.`5322`.Message.ID?,
            replyTo: IETF.RFC.`5322`.Address.List?
        ) {
            self.date = date
            self.originator = originator
            self.destination = destination
            self.messageId = messageId
            self.replyTo = replyTo
        }
    }
}
