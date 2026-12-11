extension IETF.RFC.`5322`.Message {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case invalidSubject(String, reason: String)
        case invalidMimeVersion(String, reason: String)
    }
}
