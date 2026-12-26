public import Byte
public import Cursor
import INCITS_4

#if Coder
    public import ASCII
    public import ASCII_Grammar
#else
    import ASCII
#endif

extension IETF.RFC.`5322`.Mailbox {

    @frozen public struct LocalPart: Hashable, Sendable {
        public let value: String

        init(read value: String) {
            self.value = value
        }
    }
}

extension IETF.RFC.`5322`.Mailbox.LocalPart {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let bytes = [Byte](bytes)
        guard bytes.allSatisfy({ $0.bitPattern < 0x80 }) else { throw Error.nonASCIICharacters }
        var input = ArraySlice(bytes)
        let localPart = try Self.read(&input)
        guard input.isEmpty else { throw Self.fault(in: bytes) }
        self = localPart
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(Error) -> Self {
        let start = input.checkpoint
        do throws(IETF.RFC.`5322`.Token.Error) {
            if let first = try IETF.RFC.`5322`.Word.read(&input) {
                var value = first.text
                var complete = true
                while IETF.RFC.`5322`.Token.take(0x2E, from: &input) {
                    guard let next = try IETF.RFC.`5322`.Word.read(&input) else {
                        complete = false
                        break
                    }
                    value += "."
                    value += next.text
                }
                if complete { return Self(read: value) }
            }
        } catch {
            input.seek(to: start)
            switch error {
            case .unterminatedQuotedString: throw .invalidQuotedString
            default: throw .invalidDotAtom
            }
        }
        input.seek(to: start)
        let rest = IETF.RFC.`5322`.Token.rest(&input)
        throw Self.fault(in: [Byte](rest.utf8.lazy.map(Byte.init(bitPattern:))))
    }

    static func fault(in bytes: [Byte]) -> IETF.RFC.`5322`.Mailbox.LocalPart.Error {
        let codes = bytes.map({ $0.bitPattern })
        let local = codes.split(separator: 0x40, maxSplits: 1, omittingEmptySubsequences: false).first ?? []
        if local.first == 0x22 { return .invalidQuotedString }
        if local.first == 0x2E || local.last == 0x2E { return .leadingOrTrailingDot }
        if zip(local, local.dropFirst()).contains(where: { $0 == 0x2E && $1 == 0x2E }) { return .consecutiveDots }
        return .invalidDotAtom
    }
}

extension IETF.RFC.`5322`.Mailbox.LocalPart {

    static func isDotAtomText(_ text: String) -> Bool {
        text.utf8.split(separator: 0x2E, omittingEmptySubsequences: false)
            .allSatisfy { !$0.isEmpty && $0.allSatisfy(IETF.RFC.`5322`.Atom.isText(code:)) }
    }

    public var isGenerable: Bool {
        IETF.RFC.`5322`.Token.isGenerable(value)
    }
}

extension IETF.RFC.`5322`.Mailbox.LocalPart: CustomStringConvertible {

    public var description: String {
        Self.isDotAtomText(value)
            ? value
            : IETF.RFC.`5322`.Token.quoted(value, between: 0x22, and: 0x22, escaping: [0x22, 0x5C])
    }
}

#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Mailbox.LocalPart: ASCII.Parseable {}

    extension IETF.RFC.`5322`.Mailbox.LocalPart: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            IETF.RFC.`5322`.Scan.append(value.description, into: &buffer)
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`5322`.Scan.append(value.description, into: &buffer)
        }
    }
#endif
