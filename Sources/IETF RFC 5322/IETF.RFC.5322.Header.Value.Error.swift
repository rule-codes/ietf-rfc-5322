public import ASCII

extension IETF.RFC.`5322`.Header.Value {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalidFolding(String, code: ASCII.Code, reason: String)

        case invalidCharacter(String, code: ASCII.Code, reason: String)

        case nonASCII(String)
    }
}

extension IETF.RFC.`5322`.Header.Value.Error: Swift.Hashable {}
