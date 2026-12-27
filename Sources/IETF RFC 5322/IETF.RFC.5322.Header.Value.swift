public import ASCII
public import Byte
import INCITS_4

extension IETF.RFC.`5322`.Header {
    @frozen public struct Value: Hashable {
        public let rawValue: String

        @usableFromInline
        init(
            __unchecked: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`5322`.Header.Value {

    public static func == (lhs: IETF.RFC.`5322`.Header.Value, rhs: IETF.RFC.`5322`.Header.Value) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    public static func == (lhs: IETF.RFC.`5322`.Header.Value, rhs: Self.RawValue) -> Bool {
        lhs.rawValue == rhs
    }
}

extension IETF.RFC.`5322`.Header.Value: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`5322`.Header.Value: CustomStringConvertible {

    public var description: String {
        IETF.RFC.`5322`.Token.generable(rawValue)
    }
}

extension IETF.RFC.`5322`.Header.Value {

    var text: String { rawValue }

    var octets: [Byte] {
        [Byte](rawValue.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public var isGenerable: Bool {
        IETF.RFC.`5322`.Token.isGenerable(rawValue)
    }

    func requireGenerable() throws(Error) {
        guard let code = rawValue.utf8.first(where: { !IETF.RFC.`5322`.Token.isGenerable(code: $0) }) else {
            return
        }
        throw Error.invalidCharacter(
            rawValue,
            code: IETF.RFC.`5322`.Token.ascii(code),
            reason: "Obsolete characters are read and never written"
        )
    }

    @inlinable
    internal init<Bytes: Swift::Collection>(read bytes: Bytes) throws(Error) where Bytes.Element == Byte {
        var previous: UInt8 = 0
        var isFolding = false
        var isBroken = false
        for byte in bytes {
            let code = byte.bitPattern
            guard code < 0x80 else { throw Error.nonASCII(String(decoding: bytes, as: UTF8.self)) }
            if isFolding, code != 0x20, code != 0x09 { isBroken = true }
            isFolding = previous == 0x0D && code == 0x0A
            previous = code
        }
        guard !isBroken, !isFolding else { throw Self.brokenFolding(bytes) }
        self.init(__unchecked: (), rawValue: Self.canonical(bytes))
    }
}

extension IETF.RFC.`5322`.Header.Value {

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(validating: string.utf8.lazy.map(Byte.init(bitPattern:)), text: String(string))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(validating: bytes, text: String(decoding: bytes, as: UTF8.self))
    }

    @inlinable
    internal init<Bytes: Swift::Collection>(
        validating bytes: Bytes,
        text: @autoclosure () -> String
    ) throws(Error) where Bytes.Element == Byte {

        guard bytes.allSatisfy({ $0.bitPattern < 0x80 }) else {
            throw Error.nonASCII(String(decoding: bytes, as: UTF8.self))
        }

        var isFolded = false
        var isFolding = false
        var previous: UInt8 = 0
        var control: UInt8?
        for byte in bytes {
            let code = byte.bitPattern
            if isFolding {
                guard code == 0x20 || code == 0x09 else { throw Self.brokenFolding(bytes) }
                isFolded = true
            }
            guard previous != 0x0D || code == 0x0A else { throw Self.loneReturn(bytes) }
            isFolding = code == 0x0A
            guard !isFolding || previous == 0x0D else {
                throw Error.invalidCharacter(
                    String(decoding: bytes, as: UTF8.self),
                    code: ASCII.Code.lf,
                    reason: "LF must be preceded by CR"
                )
            }
            if control == nil, IETF.RFC.`5322`.Token.isControl(code) || code == 0, code != 0x0D, !isFolding {
                control = code
            }
            previous = code
        }
        guard !isFolding else { throw Self.brokenFolding(bytes) }
        guard previous != 0x0D else { throw Self.loneReturn(bytes) }

        if let control {
            throw Error.invalidCharacter(
                Self.canonical(bytes),
                code: IETF.RFC.`5322`.Token.ascii(control),
                reason: "Control characters not allowed (except HTAB)"
            )
        }
        let isLed = bytes.first.map { $0.bitPattern == 0x20 || $0.bitPattern == 0x09 } ?? false
        self.init(__unchecked: (), rawValue: isFolded || isLed ? Self.canonical(bytes) : text())
    }

    @usableFromInline
    internal static func brokenFolding(_ bytes: some Swift::Collection<Byte>) -> IETF.RFC.`5322`.Header.Value.Error {
        .invalidFolding(
            String(decoding: bytes, as: UTF8.self),
            code: ASCII.Code.cr,
            reason: "CRLF must be followed by WSP (space or tab) for folding"
        )
    }

    @usableFromInline
    internal static func loneReturn(_ bytes: some Swift::Collection<Byte>) -> IETF.RFC.`5322`.Header.Value.Error {
        .invalidCharacter(
            String(decoding: bytes, as: UTF8.self),
            code: ASCII.Code.cr,
            reason: "CR must be followed by LF"
        )
    }

    @inlinable
    internal static func canonical<Bytes: Swift::Collection>(_ bytes: Bytes) -> String
    where Bytes.Element == Byte {
        var trimmed: [UInt8] = []
        trimmed.reserveCapacity(bytes.count)
        var isReturned = false
        for byte in bytes {
            let code = byte.bitPattern
            if isReturned, code != 0x0A { trimmed.append(0x0D) }
            let isFold = isReturned && code == 0x0A
            isReturned = code == 0x0D
            if isFold || isReturned { continue }
            if trimmed.isEmpty, code == 0x20 || code == 0x09 { continue }
            trimmed.append(code)
        }
        if isReturned { trimmed.append(0x0D) }
        return String(decoding: trimmed, as: UTF8.self)
    }
}

extension IETF.RFC.`5322`.Header.Value: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: Int) {
        self.init(
            __unchecked: (),
            rawValue: String(value)
        )
    }
}

extension IETF.RFC.`5322`.Header.Value: ExpressibleByFloatLiteral {

    public init(floatLiteral value: Double) {
        self.init(
            __unchecked: (),
            rawValue: String(value)
        )
    }
}

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Header.Value: ASCII.Parseable {}

    extension IETF.RFC.`5322`.Header.Value: ASCII.Serializable, Binary.Serializable {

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
