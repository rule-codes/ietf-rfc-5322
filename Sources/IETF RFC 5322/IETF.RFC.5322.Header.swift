public import Byte
import INCITS_4

#if Coder
    public import ASCII
    public import ASCII_Grammar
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

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard let colonIndex = bytes.firstIndex(of: Byte(bitPattern: 0x3A)) else {
            let string = String(decoding: bytes, as: UTF8.self)
            throw Error.invalidFormat(string, reason: "Missing colon separator")
        }

        var nameBytes = [Byte](bytes[..<colonIndex])
        while let last = nameBytes.last, last.bitPattern == 0x20 || last.bitPattern == 0x09 {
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
    extension IETF.RFC.`5322`.Header: ASCII.Parseable {}
#endif
