public import Byte
import INCITS_4

#if Coder
    public import ASCII
#else
    import ASCII
#endif

extension IETF.RFC.`5322` {

    @frozen public struct Header: Hashable {

        public let name: Header.Name

        public let value: Header.Value

        public init(
            name: Header.Name,
            value: Header.Value
        ) {
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`5322`.Header {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard let colonIndex = bytes.firstIndex(of: ASCII.Code.colon.byte) else {
            let string = String(decoding: bytes, as: UTF8.self)
            throw Error.invalidFormat(string, reason: "Missing colon separator")
        }

        var nameBytes = [Byte](bytes[..<colonIndex])
        while let last = nameBytes.last, last == ASCII.Code.sp.byte || last == ASCII.Code.htab.byte {
            nameBytes.removeLast()
        }
        let valueStartIndex = bytes.index(after: colonIndex)
        let valueBytes = bytes[valueStartIndex...]

        let name: IETF.RFC.`5322`.Header.Name
        do throws(IETF.RFC.`5322`.Header.Name.Error) {
            name = try IETF.RFC.`5322`.Header.Name(ascii: nameBytes)
        } catch {
            throw Error.invalidName(error)
        }

        let value: IETF.RFC.`5322`.Header.Value
        do throws(IETF.RFC.`5322`.Header.Value.Error) {
            value = try IETF.RFC.`5322`.Header.Value(read: valueBytes)
        } catch {
            throw Error.invalidValue(error)
        }

        self.init(name: name, value: value)
    }
}

extension IETF.RFC.`5322`.Header: CustomStringConvertible {

    public var description: String {
        "\(name.description): \(value.description)"
    }
}

#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Header: ASCII.Parseable {}

    extension IETF.RFC.`5322`.Header: ASCII.Serializable, Binary.Serializable {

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
