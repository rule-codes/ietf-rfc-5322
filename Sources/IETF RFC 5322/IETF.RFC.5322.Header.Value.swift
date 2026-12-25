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
            code: ASCII.Code(unchecked: Byte(bitPattern: code)),
            reason: "Obsolete characters are read and never written"
        )
    }

    @inlinable
    internal init<Bytes: Swift::Collection>(read bytes: Bytes) throws(Error) where Bytes.Element == Byte {
        guard bytes.allSatisfy({ $0.bitPattern < 0x80 }) else {
            throw Error.nonASCII(String(decoding: bytes, as: UTF8.self))
        }
        var index = bytes.startIndex
        while index != bytes.endIndex {
            let code = bytes[index].bitPattern
            bytes.formIndex(after: &index)
            guard code == 0x0D, index != bytes.endIndex, bytes[index].bitPattern == 0x0A else { continue }
            bytes.formIndex(after: &index)
            guard index != bytes.endIndex, bytes[index].bitPattern == 0x20 || bytes[index].bitPattern == 0x09 else {
                throw Error.invalidFolding(
                    String(decoding: bytes, as: UTF8.self),
                    code: ASCII.Code.cr,
                    reason: "CRLF must be followed by WSP (space or tab) for folding"
                )
            }
        }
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

        for byte in bytes {
            do throws(ASCII.Code.Error) {
                _ = try ASCII.Code(byte)
            } catch {
                throw Error.nonASCII(String(decoding: bytes, as: UTF8.self))
            }
        }

        var folded = false
        var index = bytes.startIndex
        while index != bytes.endIndex {
            let code = ASCII.Code(unchecked: bytes[index])

            if code == ASCII.Code.cr {
                let nextIndex = bytes.index(after: index)

                guard nextIndex != bytes.endIndex, ASCII.Code(unchecked: bytes[nextIndex]) == ASCII.Code.lf else {
                    let string = String(decoding: bytes, as: UTF8.self)
                    throw Error.invalidCharacter(
                        string,
                        code: code,
                        reason: "CR must be followed by LF"
                    )
                }

                let afterLFIndex = bytes.index(after: nextIndex)

                let hasWSP =
                    afterLFIndex != bytes.endIndex
                    && (ASCII.Code(unchecked: bytes[afterLFIndex]) == ASCII.Code.sp
                        || ASCII.Code(unchecked: bytes[afterLFIndex]) == ASCII.Code.htab)
                guard hasWSP else {
                    let string = String(decoding: bytes, as: UTF8.self)
                    throw Error.invalidFolding(
                        string,
                        code: code,
                        reason: "CRLF must be followed by WSP (space or tab) for folding"
                    )
                }

                folded = true
                index = afterLFIndex
            } else if code == ASCII.Code.lf {
                let string = String(decoding: bytes, as: UTF8.self)
                throw Error.invalidCharacter(
                    string,
                    code: code,
                    reason: "LF must be preceded by CR"
                )
            } else {
                index = bytes.index(after: index)
            }
        }

        var leading = false
        var invalid: ASCII.Code?
        var started = false
        Self.forEachUnfolded(bytes) { code in
            if !started {
                guard code != ASCII.Code.sp && code != ASCII.Code.htab else {
                    leading = true
                    return
                }
                started = true
            }
            if invalid == nil, !(code.isPrintable || code == ASCII.Code.htab) {
                invalid = code
            }
        }

        guard let invalid else {
            if !folded && !leading {
                self.init(__unchecked: (), rawValue: text())
            } else {
                self.init(__unchecked: (), rawValue: Self.canonical(bytes))
            }
            return
        }

        let reason: String =
            if invalid.isControl {
                "Control characters not allowed (except HTAB)"
            } else {
                "Must be printable ASCII or HTAB"
            }
        throw Error.invalidCharacter(Self.canonical(bytes), code: invalid, reason: reason)
    }

    @inlinable
    internal static func forEachUnfolded<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        _ body: (ASCII.Code) -> Void
    ) where Bytes.Element == Byte {
        var index = bytes.startIndex
        while index != bytes.endIndex {
            let code = ASCII.Code(unchecked: bytes[index])
            let next = bytes.index(after: index)
            if code == ASCII.Code.cr, next != bytes.endIndex, ASCII.Code(unchecked: bytes[next]) == ASCII.Code.lf {
                index = bytes.index(after: next)
            } else {
                body(code)
                index = next
            }
        }
    }

    @inlinable
    internal static func canonical<Bytes: Swift::Collection>(_ bytes: Bytes) -> String
    where Bytes.Element == Byte {
        var trimmed: [UInt8] = []
        trimmed.reserveCapacity(bytes.count)
        forEachUnfolded(bytes) { code in
            if trimmed.isEmpty, code == ASCII.Code.sp || code == ASCII.Code.htab { return }
            trimmed.append(code.underlying)
        }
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
