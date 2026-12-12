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
            target.write(error.description)

        case .invalidDisplayName(let name, let reason):
            target.write("Invalid display name '")
            target.write(name)
            target.write("': ")
            target.write(reason)
        }
    }
}
