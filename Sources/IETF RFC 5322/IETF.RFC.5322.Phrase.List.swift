public import Byte
public import Cursor

extension IETF.RFC.`5322`.Phrase {
    @frozen public struct List: Hashable, Sendable {

        public let phrases: [IETF.RFC.`5322`.Phrase]

        public init(_ phrases: [IETF.RFC.`5322`.Phrase]) {
            self.phrases = phrases
        }
    }
}

extension IETF.RFC.`5322`.Phrase.List {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self {
        var phrases: [IETF.RFC.`5322`.Phrase] = []
        repeat {
            if let phrase = try IETF.RFC.`5322`.Phrase.read(&input) {
                phrases.append(phrase)
            } else {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            }
        } while IETF.RFC.`5322`.Token.take(0x2C, from: &input)
        return Self(phrases)
    }
}

extension IETF.RFC.`5322`.Phrase.List: CustomStringConvertible {

    public var description: String {
        phrases.map({ $0.description }).joined(separator: ", ")
    }
}
