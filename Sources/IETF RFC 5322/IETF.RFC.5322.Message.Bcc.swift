extension IETF.RFC.`5322`.Message {

    @frozen public enum Bcc: Hashable, Sendable {

        case removed

        case kept

        case emptied
    }
}
