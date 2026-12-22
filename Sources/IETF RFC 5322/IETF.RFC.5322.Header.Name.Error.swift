public import ASCII

extension IETF.RFC.`5322`.Header.Name {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case invalidCharacter(String, code: ASCII.Code, reason: String)

        case nonASCII(String)
    }
}

extension IETF.RFC.`5322`.Header.Name.Error: Swift.Hashable {}
