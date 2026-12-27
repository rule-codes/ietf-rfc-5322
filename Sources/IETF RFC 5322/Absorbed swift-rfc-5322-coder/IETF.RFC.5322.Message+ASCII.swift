#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Message: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            var bytes: [Byte] = []
            Self.headers(of: value, into: &bytes)
            buffer.append(contentsOf: bytes.map { IETF.RFC.`5322`.Token.ascii($0.bitPattern) })
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.reserveCapacity(500 + value.body.count)
            Self.headers(of: value, into: &buffer)
            buffer.append(contentsOf: value.body)
        }

        private static func headers<Buffer: RangeReplaceableCollection>(
            of value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            for field in value.fields {
                buffer.append(contentsOf: IETF.RFC.`5322`.Header.folded(named: field.name, field.body))
                IETF.RFC.`5322`.Scan.append("\r\n", into: &buffer)
            }

            guard value.hasBody else { return }
            IETF.RFC.`5322`.Scan.append("\r\n", into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.Message: CustomStringConvertible {

        public var description: String {
            var bytes: [Byte] = []
            Self.serialize(self, into: &bytes)
            return String(decoding: bytes, as: UTF8.self)
        }
    }
#endif
