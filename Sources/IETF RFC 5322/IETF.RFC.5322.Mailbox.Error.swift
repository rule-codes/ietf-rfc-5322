extension IETF.RFC.`5322`.Mailbox {

    @frozen public enum Error: Swift::Error, Equatable {

        case missingAtSign

        case localPart(IETF.RFC.`5322`.Mailbox.LocalPart.Error)

        case domain(IETF.RFC.`1123`.Domain.Error)

        case invalidDisplayName(String, reason: String)
    }
}

extension IETF.RFC.`5322`.Mailbox.Error: Swift.Hashable {}
