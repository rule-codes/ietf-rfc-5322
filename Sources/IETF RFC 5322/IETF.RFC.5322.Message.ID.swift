public import Byte
public import IETF_RFC_1123
import INCITS_4

#if Coder
    public import ASCII
#else
    import ASCII
#endif

extension IETF.RFC.`5322`.Message {

    @frozen public struct ID: Hashable {

        package let value: [Byte]
    }
}

extension IETF.RFC.`5322`.Message.ID {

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
                throw Error.nonASCII(String(decoding: bytes, as: UTF8.self))
            }
        }
        let codes = bytes.lazy.map { ASCII.Code(unchecked: $0) }
        let count = codes.count

        var hasAtSign = false
        for code in codes where code == ASCII.Code.at {
            hasAtSign = true
            break
        }
        guard hasAtSign else {
            let string = String(decoding: bytes, as: UTF8.self)
            throw Error.missingAtSign(string)
        }

        let stripBrackets =
            count >= 2
            && codes.first == ASCII.Code.lt
            && codes.last == ASCII.Code.gt

        var result = [Byte]()
        result.reserveCapacity(count)

        for (index, code) in codes.enumerated() {

            if stripBrackets && index == 0 && code == ASCII.Code.lt {
                continue
            }

            if stripBrackets && index == count - 1 && code == ASCII.Code.gt {
                continue
            }

            guard code.isVisible && code != ASCII.Code.space else {
                let string = String(decoding: bytes, as: UTF8.self)
                throw Error.invalidCharacter(
                    string,
                    code: code,
                    reason: "Must be printable ASCII without spaces"
                )
            }

            result.append(code.byte)
        }

        self.value = result
    }
}

extension IETF.RFC.`5322`.Message.ID {

    public init(uniqueId: String, domain: IETF.RFC.`1123`.Domain) throws(Error) {
        var result = [Byte]()
        for byte in uniqueId.utf8 {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(Byte(bitPattern: byte))
            } catch {
                throw Error.nonASCII(uniqueId)
            }
            guard
                code.isVisible,
                code != ASCII.Code.space,
                code != ASCII.Code.at,
                code != ASCII.Code.lt,
                code != ASCII.Code.gt
            else {
                throw Error.invalidCharacter(
                    uniqueId,
                    code: code,
                    reason: "Unique part must be printable ASCII without spaces, angle brackets or at sign"
                )
            }
            result.append(code.byte)
        }
        guard !result.isEmpty else {
            throw Error.emptyUniqueId
        }
        result.append(ASCII.Code.at.byte)
        result.append(contentsOf: domain.name.utf8.lazy.map(Byte.init(bitPattern:)))
        self.value = result
    }
}

extension IETF.RFC.`5322`.Message.ID: CustomStringConvertible {

    public var description: String {
        "<\(String(decoding: value, as: UTF8.self))>"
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
