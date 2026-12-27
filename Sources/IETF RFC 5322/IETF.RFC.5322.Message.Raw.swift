public import Byte

extension IETF.RFC.`5322`.Message {

    @frozen public struct Raw: Hashable, Sendable {

        public let fields: [Field]

        public let body: [Byte]?

        public init(_ bytes: some Swift::Collection<Byte>) {
            let bytes = [Byte](bytes)
            var fields: [Field] = []
            var body: [Byte]?
            var rest = bytes[...]
            var open: ArraySlice<Byte> = []
            var unread: ArraySlice<Byte> = []
            while let first = rest.first {
                let text = rest.prefix { $0.bitPattern != 0x0A }
                let next = rest.dropFirst(text.count).dropFirst()
                let isReturned = text.count < rest.count && text.last?.bitPattern == 0x0D
                let line = isReturned ? text.dropLast() : text
                if line.isEmpty {
                    body = [Byte](next)
                    break
                }
                if open.isEmpty || !Self.isSpace(first) {
                    if !open.isEmpty { fields.append(Field(bytes: [Byte](open.dropLast(unread.count)))) }
                    open = rest
                }
                unread = rest.dropFirst(line.count)
                rest = next
            }
            if !open.isEmpty { fields.append(Field(bytes: [Byte](open.dropLast(unread.count)))) }
            self.fields = fields
            self.body = body
        }
    }
}

extension IETF.RFC.`5322`.Message.Raw {

    static func isSpace(_ byte: Byte) -> Bool {
        byte.bitPattern == 0x20 || byte.bitPattern == 0x09
    }

    public func headers() throws(Error) -> IETF.RFC.`5322`.Headers {
        var headers: IETF.RFC.`5322`.Headers = []
        for field in fields {
            headers.append(try field.header())
        }
        return headers
    }
}
