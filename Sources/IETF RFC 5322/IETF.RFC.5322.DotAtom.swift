public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct DotAtom: Hashable, Sendable {

        public let text: String

        public init(_ text: some StringProtocol) throws(IETF.RFC.`5322`.Token.Error) {
            let parts = text.split(separator: ".", omittingEmptySubsequences: false)
            guard parts.allSatisfy({ IETF.RFC.`5322`.Atom.isText($0) }) else { throw .notGenerable(String(text)) }
            self.text = String(text)
        }

        init(read text: String) {
            self.text = text
        }
    }
}

extension IETF.RFC.`5322`.DotAtom {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        let start = input.checkpoint
        _ = try IETF.RFC.`5322`.CFWS.read(&input)
        var text = IETF.RFC.`5322`.Atom.run(&input)
        guard !text.isEmpty else {
            input.seek(to: start)
            return nil
        }
        while true {
            let mark = input.checkpoint
            guard IETF.RFC.`5322`.Token.take(0x2E, from: &input) else { break }
            let next = IETF.RFC.`5322`.Atom.run(&input)
            guard !next.isEmpty else {
                input.seek(to: mark)
                break
            }
            text += "."
            text += next
        }
        _ = try IETF.RFC.`5322`.CFWS.read(&input)
        return Self(read: text)
    }
}

extension IETF.RFC.`5322`.DotAtom: CustomStringConvertible {

    public var description: String {
        text
    }
}
