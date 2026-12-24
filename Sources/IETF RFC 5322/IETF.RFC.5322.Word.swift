public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public enum Word: Hashable, Sendable {

        case atom(Atom)

        case quotedString(QuotedString)
    }
}

extension IETF.RFC.`5322`.Word {

    public var text: String {
        switch self {
        case .atom(let atom): atom.text
        case .quotedString(let string): string.text
        }
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        if let atom = try IETF.RFC.`5322`.Atom.read(&input) { return .atom(atom) }
        if let string = try IETF.RFC.`5322`.QuotedString.read(&input) { return .quotedString(string) }
        return nil
    }
}

extension IETF.RFC.`5322`.Word: CustomStringConvertible {

    public var description: String {
        switch self {
        case .atom(let atom): atom.description
        case .quotedString(let string): string.description
        }
    }
}
