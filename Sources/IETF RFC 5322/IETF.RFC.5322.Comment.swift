public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct Comment: Hashable, Sendable {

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

extension IETF.RFC.`5322`.Comment {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        let start = input.checkpoint
        guard IETF.RFC.`5322`.Token.take(0x28, from: &input) else { return nil }
        var text: [Byte] = []
        var depth = 0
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
                throw .unterminatedComment
            }
            switch byte.bitPattern {
            case 0x28: depth += 1

            case 0x29:
                guard depth > 0 else { return Self(read: text) }
                depth -= 1

            case 33...39, 42...91, 93...126: break
            case let code where IETF.RFC.`5322`.Token.isControl(code): break

            default:
                input.seek(to: start)
                throw .invalidCharacter(byte)
            }
            text.append(byte)
        }
    }
}

extension IETF.RFC.`5322`.Comment {

    public var isGenerable: Bool {
        IETF.RFC.`5322`.Token.isGenerable(text)
    }
}

extension IETF.RFC.`5322`.Comment: CustomStringConvertible {

    public var description: String {
        IETF.RFC.`5322`.Token.quoted(text, between: 0x28, and: 0x29, escaping: [0x28, 0x29, 0x5C])
    }
}
