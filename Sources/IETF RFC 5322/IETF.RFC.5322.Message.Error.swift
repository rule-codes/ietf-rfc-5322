extension IETF.RFC.`5322`.Message {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalidSubject(String, reason: String)

        case repeatedHeader(IETF.RFC.`5322`.Header.Name)

        case ungenerableHeader(IETF.RFC.`5322`.Header.Name)

        case lineTooLong(IETF.RFC.`5322`.Header.Name)
    }
}

extension IETF.RFC.`5322`.Message.Error: Swift.Hashable {}
