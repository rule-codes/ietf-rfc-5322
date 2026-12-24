extension IETF.RFC.`5322`.Message.Raw {

    @frozen public enum Error: Swift::Error, Equatable {

        case missingColon(IETF.RFC.`5322`.Message.Raw.Field)

        case invalidName(IETF.RFC.`5322`.Message.Raw.Field)

        case nonASCII(IETF.RFC.`5322`.Header.Name)

        case unreadable(IETF.RFC.`5322`.Header.Name)

        case missing(IETF.RFC.`5322`.Header.Name)
    }
}

extension IETF.RFC.`5322`.Message.Raw.Error: Swift.Hashable {}
