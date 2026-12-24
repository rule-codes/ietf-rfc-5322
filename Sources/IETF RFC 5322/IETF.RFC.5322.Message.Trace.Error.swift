extension IETF.RFC.`5322`.Message.Trace {

    @frozen public enum Error: Swift::Error, Hashable {

        case emptyReceived
    }
}
