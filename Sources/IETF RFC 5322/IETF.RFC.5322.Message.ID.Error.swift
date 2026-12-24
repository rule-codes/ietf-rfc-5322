public import ASCII

extension IETF.RFC.`5322`.Message.ID {

    @frozen public enum Error: Swift::Error, Equatable {

        case missingAtSign(String)

        case invalidCharacter(String, code: ASCII.Code, reason: String)

        case nonASCII(String)

        case emptyUniqueId

        case notGenerable(String)
    }
}

extension IETF.RFC.`5322`.Message.ID.Error: Swift.Hashable {}
