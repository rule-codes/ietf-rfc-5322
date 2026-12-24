extension IETF.RFC.`5322`.Message.Destination {

    @frozen public enum Error: Swift::Error, Hashable {

        case emptyTo

        case emptyCc
    }
}
