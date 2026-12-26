import ASCII
public import Byte
public import Cursor

extension IETF.RFC.`5322`.Message.ID {
    @frozen public struct List: Hashable, Sendable {

        public let ids: [IETF.RFC.`5322`.Message.ID]

        public init(_ ids: [IETF.RFC.`5322`.Message.ID]) {
            self.ids = ids
        }
    }
}

extension IETF.RFC.`5322`.Message.ID.List {

    public init(_ string: some StringProtocol) throws(IETF.RFC.`5322`.Message.ID.Error) {
        guard string.utf8.allSatisfy({ $0 < 0x80 }) else { throw .nonASCII(String(string)) }
        var input = ArraySlice<Byte>(string.utf8.lazy.map(Byte.init(bitPattern:)))
        let list = try Self.read(&input)
        guard input.isEmpty else {
            throw .invalidCharacter(
                String(string),
                code: .init(unchecked: input[input.startIndex]),
                reason: "Neither a message identifier nor a phrase (RFC 5322 4.5.4)"
            )
        }
        self = list
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Message.ID.Error) -> Self {
        var ids: [IETF.RFC.`5322`.Message.ID] = []
        while true {
            let mark = input.checkpoint
            var phrased = false
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
                if IETF.RFC.`5322`.Token.peek(&input) != 0x3C {
                    phrased = try IETF.RFC.`5322`.Phrase.read(&input) != nil
                    if !phrased { break }
                }
            } catch {
                input.seek(to: mark)
                break
            }
            if !phrased { ids.append(try IETF.RFC.`5322`.Message.ID.read(&input)) }
        }
        return Self(ids)
    }

    public var isGenerable: Bool {
        !ids.isEmpty && ids.allSatisfy({ $0.isGenerable })
    }
}

extension IETF.RFC.`5322`.Message.ID.List: CustomStringConvertible {

    public var description: String {
        ids.map({ $0.description }).joined(separator: " ")
    }
}
