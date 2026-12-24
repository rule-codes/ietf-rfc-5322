public import Byte
public import Cursor

extension IETF.RFC.`5322`.Whitespace {
    @frozen public struct Folding: Hashable, Sendable {

        public let text: [Byte]
    }
}

extension IETF.RFC.`5322`.Whitespace.Folding {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> Self? {
        var text: [Byte] = []
        while true {
            let mark = input.checkpoint
            if IETF.RFC.`5322`.Token.take(0x0D, from: &input), !IETF.RFC.`5322`.Token.take(0x0A, from: &input) {
                input.seek(to: mark)
                break
            }
            guard let byte = input.next(), byte.bitPattern == 0x20 || byte.bitPattern == 0x09 else {
                input.seek(to: mark)
                break
            }
            text.append(byte)
        }
        return text.isEmpty ? nil : Self(text: text)
    }
}
