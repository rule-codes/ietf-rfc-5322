public import Byte
public import Cursor
public import IETF_RFC_1123
import INCITS_4

#if Coder
    public import ASCII
    public import ASCII_Grammar
#else
    import ASCII
#endif

extension IETF.RFC.`5322`.Message {

    @frozen public struct ID: Hashable, Sendable {

        public let idLeft: String

        public let idRight: String

        init(read idLeft: String, _ idRight: String) {
            self.idLeft = idLeft
            self.idRight = idRight
        }
    }
}

extension IETF.RFC.`5322`.Message.ID {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let bytes = [Byte](bytes)
        var text: String { String(decoding: bytes, as: UTF8.self) }
        guard bytes.allSatisfy({ $0.bitPattern < 0x80 }) else { throw Error.nonASCII(text) }
        guard bytes.contains(where: { $0.bitPattern == 0x40 }) else { throw Error.missingAtSign(text) }
        var input = ArraySlice(bytes)
        let origin = input.checkpoint
        let identifier: Self
        do throws(IETF.RFC.`5322`.Token.Error) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
        } catch {
            throw Self.fault(&input, from: origin, at: input.first)
        }
        identifier =
            try input.first?.bitPattern == 0x3C ? Self.read(&input) : Self.sides(&input, from: origin)
        guard input.isEmpty else { throw Self.fault(&input, from: origin, at: input.first) }
        self = identifier
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(Error) -> Self {
        let start = input.checkpoint
        do throws(IETF.RFC.`5322`.Token.Error) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
        } catch {
            throw Self.fault(&input, from: start, at: nil)
        }
        guard IETF.RFC.`5322`.Token.take(0x3C, from: &input) else {
            throw Self.fault(&input, from: start)
        }
        let identifier = try Self.sides(&input, from: start)
        guard IETF.RFC.`5322`.Token.take(0x3E, from: &input) else {
            throw Self.fault(&input, from: start)
        }
        do throws(IETF.RFC.`5322`.Token.Error) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
        } catch {
            throw Self.fault(&input, from: start, at: nil)
        }
        return identifier
    }

    private static func sides<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input,
        from start: Input.Checkpoint
    ) throws(Error) -> Self {
        let left: IETF.RFC.`5322`.Mailbox.LocalPart
        do throws(IETF.RFC.`5322`.Mailbox.LocalPart.Error) {
            left = try IETF.RFC.`5322`.Mailbox.LocalPart.read(&input)
        } catch {
            throw Self.fault(&input, from: start)
        }
        guard IETF.RFC.`5322`.Token.take(0x40, from: &input) else {
            throw Self.fault(&input, from: start)
        }
        do throws(IETF.RFC.`5322`.Domain.Error) {
            return Self(read: left.value, try IETF.RFC.`5322`.Domain.read(&input).name)
        } catch {
            throw Self.fault(&input, from: start)
        }
    }

    private static func fault<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input,
        from start: Input.Checkpoint
    ) -> IETF.RFC.`5322`.Message.ID.Error {
        let byte = IETF.RFC.`5322`.Token.peek(&input).map(Byte.init(bitPattern:))
        return Self.fault(&input, from: start, at: byte)
    }

    private static func fault<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input,
        from start: Input.Checkpoint,
        at byte: Byte?
    ) -> IETF.RFC.`5322`.Message.ID.Error {
        input.seek(to: start)
        let rest = IETF.RFC.`5322`.Token.rest(&input)
        guard rest.utf8.allSatisfy({ $0 < 0x80 }) else { return .nonASCII(rest) }
        return .invalidCharacter(
            rest,
            code: ASCII.Code(unchecked: byte ?? Byte(bitPattern: 0x40)),
            reason: "Not a message identifier (RFC 5322 3.6.4)"
        )
    }
}

extension IETF.RFC.`5322`.Message.ID {

    public init(uniqueId: String, domain: IETF.RFC.`5322`.Domain) throws(Error) {
        guard !uniqueId.isEmpty else { throw Error.emptyUniqueId }
        guard uniqueId.utf8.allSatisfy({ $0 < 0x80 }) else { throw Error.nonASCII(uniqueId) }
        guard IETF.RFC.`5322`.Mailbox.LocalPart.isDotAtomText(uniqueId) else {
            let other = uniqueId.utf8.first { $0 != 0x2E && !IETF.RFC.`5322`.Atom.isText(code: $0) } ?? 0x2E
            throw Error.invalidCharacter(
                uniqueId,
                code: ASCII.Code(unchecked: Byte(bitPattern: other)),
                reason: "Unique part must be dot-atom-text (RFC 5322 3.6.4)"
            )
        }
        guard domain.isGenerable else { throw Error.notGenerable(domain.name) }
        self.init(read: uniqueId, domain.name)
    }

    @_disfavoredOverload
    public init(uniqueId: String, domain: IETF.RFC.`1123`.Domain) throws(Error) {
        try self.init(uniqueId: uniqueId, domain: IETF.RFC.`5322`.Domain(domain))
    }

    public var isGenerable: Bool {
        guard IETF.RFC.`5322`.Mailbox.LocalPart.isDotAtomText(idLeft) else { return false }
        guard idRight.utf8.first == 0x5B else { return true }
        return idRight.utf8.dropFirst().dropLast().allSatisfy(IETF.RFC.`5322`.Domain.isDtext(code:))
    }
}

extension IETF.RFC.`5322`.Message.ID: CustomStringConvertible {

    public var description: String {
        "<\(IETF.RFC.`5322`.Mailbox.LocalPart(read: idLeft))@\(idRight)>"
    }
}

#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Message.ID: ASCII.Parseable {}

    extension IETF.RFC.`5322`.Message.ID: ASCII.Serializable, Binary.Serializable {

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
