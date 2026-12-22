extension IETF.RFC.`5322`.Message {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalidSubject(String, reason: String)
    }
}

extension IETF.RFC.`5322`.Message.Error: Swift.Hashable {}
