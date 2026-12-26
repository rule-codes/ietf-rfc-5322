public import Byte
public import Cursor

extension IETF.RFC.`5322`.Mailbox {
    @frozen public struct List: Hashable, Sendable {

        public let mailboxes: [IETF.RFC.`5322`.Mailbox]

        public init(_ mailboxes: [IETF.RFC.`5322`.Mailbox]) {
            self.mailboxes = mailboxes
        }
    }
}

extension IETF.RFC.`5322`.Mailbox.List {

    public init(_ string: some StringProtocol) throws(IETF.RFC.`5322`.Mailbox.Error) {
        var input = ArraySlice<Byte>(string.utf8.lazy.map(Byte.init(bitPattern:)))
        let list = try Self.read(&input)
        guard input.isEmpty else { throw .invalidSyntax(String(string)) }
        self = list
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Mailbox.Error) -> Self {
        let start = input.checkpoint
        let mailboxes = try Self.members(&input)
        guard !mailboxes.isEmpty else {
            input.seek(to: start)
            throw .invalidSyntax(IETF.RFC.`5322`.Token.rest(&input))
        }
        return Self(mailboxes)
    }

    static func members<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Mailbox.Error) -> [IETF.RFC.`5322`.Mailbox] {
        var mailboxes: [IETF.RFC.`5322`.Mailbox] = []
        while true {
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            } catch {
                throw .token(error)
            }
            if IETF.RFC.`5322`.Token.take(0x2C, from: &input) { continue }
            if IETF.RFC.`5322`.Token.endsList(&input) { break }
            mailboxes.append(try IETF.RFC.`5322`.Mailbox.read(&input))
            guard IETF.RFC.`5322`.Token.take(0x2C, from: &input) else { break }
        }
        return mailboxes
    }

    public var isGenerable: Bool {
        !mailboxes.isEmpty && mailboxes.allSatisfy({ $0.isGenerable })
    }
}

extension IETF.RFC.`5322`.Mailbox.List: CustomStringConvertible {

    public var description: String {
        mailboxes.map({ $0.description }).joined(separator: ", ")
    }
}
