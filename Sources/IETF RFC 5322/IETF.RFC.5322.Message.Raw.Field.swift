public import Byte

extension IETF.RFC.`5322`.Message.Raw {

    @frozen public struct Field: Hashable, Sendable {

        public let bytes: [Byte]

        public init(bytes: [Byte]) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`5322`.Message.Raw.Field {

    public var name: IETF.RFC.`5322`.Header.Name? {
        guard let colon else { return nil }
        var name = bytes[..<colon]
        while let last = name.last, IETF.RFC.`5322`.Message.Raw.isSpace(last) {
            name = name.dropLast()
        }
        do throws(IETF.RFC.`5322`.Header.Name.Error) {
            return try IETF.RFC.`5322`.Header.Name(ascii: name)
        } catch {
            return nil
        }
    }

    public var value: [Byte]? {
        guard let colon else { return nil }
        var value: [Byte] = []
        for byte in bytes[(colon + 1)...] {
            guard byte.bitPattern == 0x0A else {
                value.append(byte)
                continue
            }
            if value.last?.bitPattern == 0x0D { value.removeLast() }
        }
        return value
    }

    public func header() throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Header {
        guard let value else { throw .missingColon(self) }
        guard let name else { throw .invalidName(self) }
        do throws(IETF.RFC.`5322`.Header.Value.Error) {
            return IETF.RFC.`5322`.Header(name: name, value: try IETF.RFC.`5322`.Header.Value(read: value))
        } catch {
            throw .nonASCII(name)
        }
    }

    private var colon: Int? {
        bytes.firstIndex { $0.bitPattern == 0x3A }
    }
}
