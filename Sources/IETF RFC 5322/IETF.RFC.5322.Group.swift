public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct Group: Hashable, Sendable {

        public let displayName: String

        public let mailboxes: [IETF.RFC.`5322`.Mailbox]

        public init(
            displayName: String,
            mailboxes: [IETF.RFC.`5322`.Mailbox] = []
        ) throws(IETF.RFC.`5322`.Mailbox.Error) {
            if let reason = displayName.rfc5322FieldBodyInjectionReason {
                throw .invalidDisplayName(displayName, reason: reason)
            }
            guard !displayName.isEmpty else {
                throw .invalidDisplayName(displayName, reason: "a group has a display name")
            }
            self.init(read: displayName, mailboxes: mailboxes)
        }

        init(read displayName: String, mailboxes: [IETF.RFC.`5322`.Mailbox]) {
            self.displayName = displayName
            self.mailboxes = mailboxes
        }
    }
}

extension IETF.RFC.`5322`.Group {

    public init(_ string: some StringProtocol) throws(IETF.RFC.`5322`.Mailbox.Error) {
        var input = ArraySlice<Byte>(string.utf8.lazy.map(Byte.init(bitPattern:)))
        let group = try Self.read(&input)
        guard input.isEmpty else { throw .invalidSyntax(String(string)) }
        self = group
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Mailbox.Error) -> Self {
        let start = input.checkpoint
        do throws(IETF.RFC.`5322`.Mailbox.Error) {
            var name: String?
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
                if let phrase = try IETF.RFC.`5322`.Phrase.read(&input),
                    IETF.RFC.`5322`.Token.take(0x3A, from: &input)
                {
                    name = phrase.text
                }
            } catch {
                throw .token(error)
            }
            guard let name else {
                input.seek(to: start)
                throw .invalidSyntax(IETF.RFC.`5322`.Token.rest(&input))
            }
            let mailboxes = try IETF.RFC.`5322`.Mailbox.List.members(&input)
            guard IETF.RFC.`5322`.Token.take(0x3B, from: &input) else {
                throw .invalidSyntax(IETF.RFC.`5322`.Token.rest(&input))
            }
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            } catch {
                throw .token(error)
            }
            return Self(read: name, mailboxes: mailboxes)
        } catch {
            input.seek(to: start)
            throw error
        }
    }

    public var isGenerable: Bool {
        !displayName.isEmpty && IETF.RFC.`5322`.Token.isGenerable(displayName)
            && mailboxes.allSatisfy({ $0.isGenerable })
    }
}

extension IETF.RFC.`5322`.Group: CustomStringConvertible {

    public var description: String {
        let members = mailboxes.map({ $0.description }).joined(separator: ", ")
        return "\(IETF.RFC.`5322`.Phrase(read: displayName)):\(members.isEmpty ? "" : " ")\(members);"
    }
}
