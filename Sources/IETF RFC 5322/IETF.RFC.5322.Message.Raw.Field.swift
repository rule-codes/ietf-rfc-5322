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
        var name = bytes.prefix { $0.bitPattern != 0x3A }
        guard name.count < bytes.count else { return nil }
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
        let rest = bytes.drop { $0.bitPattern != 0x3A }
        guard !rest.isEmpty else { return nil }
        var value: [Byte] = []
        value.reserveCapacity(rest.count)
        for byte in rest.dropFirst() {
            guard byte.bitPattern == 0x0A else {
                value.append(byte)
                continue
            }
            if value.last?.bitPattern == 0x0D { _ = value.popLast() }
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
}
