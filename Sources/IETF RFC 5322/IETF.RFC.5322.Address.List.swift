public import Byte
public import Cursor

extension IETF.RFC.`5322`.Address {
    @frozen public struct List: Hashable, Sendable {

        public let addresses: [IETF.RFC.`5322`.Address]

        public init(_ addresses: [IETF.RFC.`5322`.Address]) {
            self.addresses = addresses
        }
    }
}

extension IETF.RFC.`5322`.Address.List {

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
        var addresses: [IETF.RFC.`5322`.Address] = []
        while true {
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            } catch {
                throw .token(error)
            }
            if IETF.RFC.`5322`.Token.take(0x2C, from: &input) { continue }
            if IETF.RFC.`5322`.Token.endsList(&input) { break }
            addresses.append(try IETF.RFC.`5322`.Address.read(&input))
            guard IETF.RFC.`5322`.Token.take(0x2C, from: &input) else { break }
        }
        guard !addresses.isEmpty else {
            input.seek(to: start)
            throw .invalidSyntax(IETF.RFC.`5322`.Token.rest(&input))
        }
        return Self(addresses)
    }

    public var isGenerable: Bool {
        !addresses.isEmpty && addresses.allSatisfy({ $0.isGenerable })
    }
}

extension IETF.RFC.`5322`.Address.List: CustomStringConvertible {

    public var description: String {
        addresses.map({ $0.description }).joined(separator: ", ")
    }
}
