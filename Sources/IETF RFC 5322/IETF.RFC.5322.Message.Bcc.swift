extension IETF.RFC.`5322`.Message {

    @frozen public enum Bcc: Hashable {

        case removed

        case kept

        case emptied
    }
}
