public import Byte

extension IETF.RFC.`5322`.Message {

    @frozen public struct Raw: Hashable, Sendable {

        public let fields: [Field]

        public let body: [Byte]?

        public init(_ bytes: some Swift::Collection<Byte>) {
            let bytes = [Byte](bytes)
            var fields: [[Byte]] = []
            var ending: [Byte] = []
            var body: [Byte]?
            var start = 0
            while start < bytes.count {
                var end = start
                while end < bytes.count, bytes[end].bitPattern != 0x0A { end += 1 }
                let next = end < bytes.count ? end + 1 : end
                var stop = end
                if end < bytes.count, stop > start, bytes[stop - 1].bitPattern == 0x0D { stop -= 1 }
                if stop == start {
                    body = [Byte](bytes[next...])
                    break
                }
                let line = bytes[start..<stop]
                if !fields.isEmpty, Self.isSpace(bytes[start]) {
                    fields[fields.index(before: fields.endIndex)] += ending + line
                } else {
                    fields.append([Byte](line))
                }
                ending = [Byte](bytes[stop..<next])
                start = next
            }
            self.fields = fields.map(Field.init(bytes:))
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
