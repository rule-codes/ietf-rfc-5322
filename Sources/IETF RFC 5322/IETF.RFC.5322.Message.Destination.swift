extension IETF.RFC.`5322`.Message {

    @frozen public struct Destination: Hashable, Sendable {

        public let to: IETF.RFC.`5322`.Address.List?

        public let cc: IETF.RFC.`5322`.Address.List?

        public let bcc: IETF.RFC.`5322`.Address.List?

        public init() {
            self.to = nil
            self.cc = nil
            self.bcc = nil
        }

        public init(
            to: IETF.RFC.`5322`.Address.List?,
            cc: IETF.RFC.`5322`.Address.List? = nil,
            bcc: IETF.RFC.`5322`.Address.List? = nil
        ) throws(Error) {
            if let to, to.addresses.isEmpty { throw .emptyTo }
            if let cc, cc.addresses.isEmpty { throw .emptyCc }
            self.init(read: to, cc: cc, bcc: bcc)
        }

        init(
            read to: IETF.RFC.`5322`.Address.List?,
            cc: IETF.RFC.`5322`.Address.List?,
            bcc: IETF.RFC.`5322`.Address.List?
        ) {
            self.to = to
            self.cc = cc
            self.bcc = bcc
        }
    }
}
