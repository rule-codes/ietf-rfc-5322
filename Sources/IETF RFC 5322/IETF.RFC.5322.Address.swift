public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public enum Address: Hashable, Sendable {

        case mailbox(Mailbox)

        case group(Group)
    }
}

extension IETF.RFC.`5322`.Address {

    public init(_ string: some StringProtocol) throws(IETF.RFC.`5322`.Mailbox.Error) {
        var input = ArraySlice<Byte>(string.utf8.lazy.map(Byte.init(bitPattern:)))
        let address = try Self.read(&input)
        guard input.isEmpty else { throw .invalidSyntax(String(string)) }
        self = address
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Mailbox.Error) -> Self {
        let start = input.checkpoint
        var grouped = false
        do throws(IETF.RFC.`5322`.Token.Error) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
            if try IETF.RFC.`5322`.Phrase.read(&input) != nil {
                grouped = IETF.RFC.`5322`.Token.take(0x3A, from: &input)
            }
        } catch {
            input.seek(to: start)
            throw .token(error)
        }
        input.seek(to: start)
        guard grouped else { return .mailbox(try IETF.RFC.`5322`.Mailbox.read(&input)) }
        return .group(try IETF.RFC.`5322`.Group.read(&input))
    }

    public var mailboxes: [IETF.RFC.`5322`.Mailbox] {
        switch self {
        case .mailbox(let mailbox): [mailbox]
        case .group(let group): group.mailboxes
        }
    }

    public var isGenerable: Bool {
        switch self {
        case .mailbox(let mailbox): mailbox.isGenerable
        case .group(let group): group.isGenerable
        }
    }
}

extension IETF.RFC.`5322`.Address: CustomStringConvertible {

    public var description: String {
        switch self {
        case .mailbox(let mailbox): mailbox.description
        case .group(let group): group.description
        }
    }
}
