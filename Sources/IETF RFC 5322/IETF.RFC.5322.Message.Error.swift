extension IETF.RFC.`5322`.Message {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalidText(IETF.RFC.`5322`.Header.Name, reason: String)

        case repeatedHeader(IETF.RFC.`5322`.Header.Name)

        case ungenerableHeader(IETF.RFC.`5322`.Header.Name)

        case lineTooLong(IETF.RFC.`5322`.Header.Name)

        case emptyField(IETF.RFC.`5322`.Header.Name)

        case nullInBody

        case bareLineBreakInBody

        case bodyLineTooLong
    }
}

extension IETF.RFC.`5322`.Message.Error: Swift.Hashable {}
