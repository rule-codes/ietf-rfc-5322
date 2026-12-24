extension IETF.RFC.`5322`.Mailbox {

    @frozen public enum Error: Swift::Error, Equatable {

        case missingAtSign

        case localPart(IETF.RFC.`5322`.Mailbox.LocalPart.Error)

        case domain(IETF.RFC.`5322`.Domain.Error)

        case invalidDisplayName(String, reason: String)

        case invalidSyntax(String)

        case token(IETF.RFC.`5322`.Token.Error)

        case notGenerable(String)
    }
}

extension IETF.RFC.`5322`.Mailbox.Error: Swift.Hashable {}
