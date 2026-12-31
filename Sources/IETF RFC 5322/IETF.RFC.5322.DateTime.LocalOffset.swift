extension IETF.RFC.`5322`.DateTime {

    @frozen public enum LocalOffset: Hashable {
        case known

        case unknown
    }
}
