public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct QuotedString: Hashable, Sendable {

        public let text: String

        public init(_ text: some StringProtocol) throws(IETF.RFC.`5322`.Token.Error) {
            guard IETF.RFC.`5322`.Token.isGenerable(text) else { throw .notGenerable(String(text)) }
            self.text = String(text)
        }

        init(read text: [Byte]) {
            self.text = String(decoding: text.lazy.map({ $0.bitPattern }), as: UTF8.self)
        }
    }
}

extension IETF.RFC.`5322`.QuotedString {

    static func content<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> [Byte]? {
        let start = input.checkpoint
        guard IETF.RFC.`5322`.Token.take(0x22, from: &input) else { return nil }
        var text: [Byte] = []
        while true {
            if let folding = IETF.RFC.`5322`.Whitespace.Folding.read(&input) {
                text.append(contentsOf: folding.text)
                continue
            }
            if let pair = IETF.RFC.`5322`.QuotedPair.read(&input) {
                text.append(pair.byte)
                continue
            }
            guard let byte = input.next() else {
                input.seek(to: start)
                throw .unterminatedQuotedString
            }
            switch byte.bitPattern {
            case 0x22: return text
            case 33, 35...91, 93...126: break
            case let code where IETF.RFC.`5322`.Token.isControl(code): break

            default:
                input.seek(to: start)
                throw .invalidCharacter(byte)
            }
            text.append(byte)
        }
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        let start = input.checkpoint
        _ = try IETF.RFC.`5322`.CFWS.read(&input)
        guard let text = try content(&input) else {
            input.seek(to: start)
            return nil
        }
        _ = try IETF.RFC.`5322`.CFWS.read(&input)
        return Self(read: text)
    }
}

extension IETF.RFC.`5322`.QuotedString {

    public var isGenerable: Bool {
        IETF.RFC.`5322`.Token.isGenerable(text)
    }
}

extension IETF.RFC.`5322`.QuotedString: CustomStringConvertible {

    public var description: String {
        IETF.RFC.`5322`.Token.quoted(text, between: 0x22, and: 0x22, escaping: [0x22, 0x5C])
    }
}
