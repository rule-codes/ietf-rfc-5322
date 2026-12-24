extension IETF.RFC.`5322`.Header {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalidFormat(String, reason: String)

        case invalidName(IETF.RFC.`5322`.Header.Name.Error)

        case invalidValue(IETF.RFC.`5322`.Header.Value.Error)

        case lineTooLong(IETF.RFC.`5322`.Header.Name)
    }
}

extension IETF.RFC.`5322`.Header.Error: Swift.Hashable {}
