public import ASCII

extension IETF.RFC.`5322`.Message.ID {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case missingAtSign(String)

        case invalidCharacter(String, code: ASCII.Code, reason: String)

        case nonASCII(String)

        case emptyUniqueId
    }
}
