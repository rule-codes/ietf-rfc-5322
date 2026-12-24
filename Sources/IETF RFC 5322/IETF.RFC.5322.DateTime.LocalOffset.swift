extension IETF.RFC.`5322`.DateTime {

    @frozen public enum LocalOffset: Hashable, Sendable {
        case known

        case unknown
    }
}
