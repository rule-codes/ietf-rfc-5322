public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct Phrase: Hashable, Sendable {

        public let text: String

        public init(_ text: some StringProtocol) throws(IETF.RFC.`5322`.Token.Error) {
            guard IETF.RFC.`5322`.Token.isGenerable(text) else { throw .notGenerable(String(text)) }
            self.text = String(text)
        }

        init(read text: String) {
            self.text = text
        }
    }
}

extension IETF.RFC.`5322`.Phrase {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        let start = input.checkpoint
        var text = ""
        var words = 0
        while true {
            let spaced = try IETF.RFC.`5322`.CFWS.read(&input) != nil
            let next: String
            let atom = IETF.RFC.`5322`.Atom.run(&input)
            if !atom.isEmpty {
                next = atom
            } else if let content = try IETF.RFC.`5322`.QuotedString.content(&input) {
                next = String(decoding: content.lazy.map({ $0.bitPattern }), as: UTF8.self)
            } else if words > 0, IETF.RFC.`5322`.Token.take(0x2E, from: &input) {
                next = "."
            } else {
                break
            }
            if spaced, words > 0 { text += " " }
            text += next
            words += 1
        }
        guard words > 0 else {
            input.seek(to: start)
            return nil
        }
        return Self(read: text)
    }
}

extension IETF.RFC.`5322`.Phrase {

    public var isGenerable: Bool {
        IETF.RFC.`5322`.Token.isGenerable(text)
    }
}

extension IETF.RFC.`5322`.Phrase: CustomStringConvertible {

    public var description: String {
        guard isAtoms else {
            return IETF.RFC.`5322`.Token.quoted(text, between: 0x22, and: 0x22, escaping: [0x22, 0x5C])
        }
        return text
    }

    private var isAtoms: Bool {
        var rest = text[...]
        while let space = rest.firstIndex(of: " ") {
            guard IETF.RFC.`5322`.Atom.isText(rest[..<space]) else { return false }
            rest = rest[rest.index(after: space)...]
        }
        return IETF.RFC.`5322`.Atom.isText(rest)
    }
}
