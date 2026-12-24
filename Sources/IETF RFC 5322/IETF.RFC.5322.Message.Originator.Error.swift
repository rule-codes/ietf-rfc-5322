extension IETF.RFC.`5322`.Message.Originator {

    @frozen public enum Error: Swift::Error, Hashable {

        case emptyFrom

        case missingSender

        case senderNamesSeveral
    }
}
