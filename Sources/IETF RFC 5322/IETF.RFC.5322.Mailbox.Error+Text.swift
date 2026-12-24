extension IETF.RFC.`5322`.Mailbox.Error: TextOutputStreamable {

    public func write<Target: TextOutputStream>(to target: inout Target) {
        switch self {
        case .missingAtSign:
            target.write("Missing @ sign")

        case .localPart(let error):
            target.write("Invalid local part: ")
            error.write(to: &target)

        case .domain(let error):
            target.write("Invalid domain: ")
            switch error {
            case .invalid(let text): target.write(text)
            case .token: target.write("malformed comment")
            }

        case .invalidDisplayName(let name, let reason):
            target.write("Invalid display name '")
            target.write(name)
            target.write("': ")
            target.write(reason)

        case .invalidSyntax(let text):
            target.write("Not an address: ")
            target.write(text)

        case .token:
            target.write("Malformed comment or quoted string")

        case .notGenerable(let text):
            target.write("Read in an obsolete form and not writable: ")
            target.write(text)
        }
    }
}
