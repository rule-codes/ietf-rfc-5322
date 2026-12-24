extension IETF.RFC.`5322`.Message {

    @frozen public enum Block: Hashable, Sendable {

        case trace(Trace)

        case resent(Resent)
    }
}
