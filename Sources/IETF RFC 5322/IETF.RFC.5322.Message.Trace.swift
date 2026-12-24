extension IETF.RFC.`5322`.Message {

    @frozen public struct Trace: Hashable, Sendable {

        public let returnPath: Path?

        public let received: [Received]

        public let additionalHeaders: IETF.RFC.`5322`.Headers

        public init(
            returnPath: Path? = nil,
            received: [Received],
            additionalHeaders: IETF.RFC.`5322`.Headers = []
        ) throws(Error) {
            guard !received.isEmpty else { throw .emptyReceived }
            self.init(read: received, returnPath: returnPath, additionalHeaders: additionalHeaders)
        }

        init(read received: [Received], returnPath: Path?, additionalHeaders: IETF.RFC.`5322`.Headers) {
            self.returnPath = returnPath
            self.received = received
            self.additionalHeaders = additionalHeaders
        }
    }
}
