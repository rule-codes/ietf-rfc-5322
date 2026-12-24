public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct QuotedPair: Hashable, Sendable {

        public let byte: Byte
    }
}

extension IETF.RFC.`5322`.QuotedPair {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> Self? {
        let mark = input.checkpoint
        guard IETF.RFC.`5322`.Token.take(0x5C, from: &input), let byte = input.next(), byte.bitPattern < 0x80 else {
            input.seek(to: mark)
            return nil
        }
        return Self(byte: byte)
    }
}
