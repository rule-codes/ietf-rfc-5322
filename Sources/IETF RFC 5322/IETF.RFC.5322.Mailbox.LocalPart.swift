public import Byte
import INCITS_4

#if Coder
    public import ASCII
#else
    import ASCII
#endif

extension IETF.RFC.`5322`.Mailbox {

    @frozen public struct LocalPart: Hashable {
        package let storage: Storage
    }
}

extension IETF.RFC.`5322`.Mailbox.LocalPart {
}

extension IETF.RFC.`5322`.Mailbox.LocalPart {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(validating: [Byte](bytes))
    }

    private init(validating bytes: [Byte]) throws(Error) {

        for byte in bytes {
            do throws(ASCII.Code.Error) {
                _ = try ASCII.Code(byte)
            } catch {
                throw Error.nonASCIICharacters
            }
        }
        let codes = bytes.lazy.map { ASCII.Code(unchecked: $0) }
        let count = codes.count

        guard count <= IETF.RFC.`5322`.Mailbox.Limits.maxLength else {
            throw Error.tooLong(count)
        }

        guard let first = codes.first, let last = codes.last else {
            throw Error.invalidDotAtom
        }

        if first == ASCII.Code.quotationMark && last == ASCII.Code.quotationMark && count >= 2 {

            var skipNext = false

            for code in codes.dropFirst().dropLast() {
                if skipNext {
                    skipNext = false
                    continue
                }

                if code == ASCII.Code.backslash {

                    skipNext = true
                } else if code == ASCII.Code.quotationMark || code == ASCII.Code.cr
                    || code == ASCII.Code.lf
                {

                    throw Error.invalidQuotedString
                }
            }

            if skipNext {
                throw Error.invalidQuotedString
            }

            self.storage = .quoted(bytes)
        } else {

            guard first != ASCII.Code.period && last != ASCII.Code.period else {
                throw Error.leadingOrTrailingDot
            }

            var previousCode: ASCII.Code?
            for code in codes {

                if code == ASCII.Code.period && previousCode == ASCII.Code.period {
                    throw Error.consecutiveDots
                }
                previousCode = code

                guard code == ASCII.Code.period || IETF.RFC.`5322`.isAtext(code) else {
                    throw Error.invalidDotAtom
                }
            }

            self.storage = .dotAtom(bytes)
        }
    }
}

extension IETF.RFC.`5322`.Mailbox.LocalPart: CustomStringConvertible {

    public var description: String {
        switch storage {
        case .dotAtom(let bytes), .quoted(let bytes):
            String(decoding: bytes, as: UTF8.self)
        }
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
