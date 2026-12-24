#if Coder
    public import ASCII
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Message: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            var bytes: [Byte] = []
            Self.headers(of: value, into: &bytes)
            buffer.append(contentsOf: bytes.lazy.map(ASCII.Code.init(unchecked:)))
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
            Self.line(named: "From", value.from.description, into: &buffer)
            Self.line(named: "To", Self.list(value.to), into: &buffer)

            if let cc = value.cc, !cc.isEmpty {
                Self.line(named: "Cc", Self.list(cc), into: &buffer)
            }

            Self.line(named: "Subject", value.subject, into: &buffer)
            Self.line(named: "Date", value.date.description, into: &buffer)
            Self.line(named: "Message-ID", value.messageId.description, into: &buffer)

            if let replyTo = value.replyTo {
                Self.line(named: "Reply-To", replyTo.description, into: &buffer)
            }

            for header in value.additionalHeaders {
                Self.line(named: header.name.description, header.value.description, into: &buffer)
            }

            IETF.RFC.`5322`.Scan.append("\r\n", into: &buffer)
        }

        private static func line<Buffer: RangeReplaceableCollection>(
            named name: String,
            _ body: String,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`5322`.Scan.append(name, into: &buffer)
            IETF.RFC.`5322`.Scan.append(": ", into: &buffer)
            buffer.append(contentsOf: Self.folded(body, column: name.utf8.count + 2))
            IETF.RFC.`5322`.Scan.append("\r\n", into: &buffer)
        }

        private static let lineLength = 78

        private static func folded(_ body: String, column: Int) -> [Byte] {
            var result: [Byte] = []
            var lineStart = -column
            var breakIndex: Int?
            for byte in body.utf8.lazy.map(Byte.init(bitPattern:)) {
                if IETF.RFC.`5322`.Scan.isWhitespace(byte),
                    let last = result.last, !IETF.RFC.`5322`.Scan.isWhitespace(last),
                    result.count > lineStart
                {
                    breakIndex = result.count
                }
                result.append(byte)
                if result.count - lineStart > Self.lineLength, let index = breakIndex {
                    result.insert(contentsOf: [Byte(bitPattern: 0x0D), Byte(bitPattern: 0x0A)], at: index)
                    lineStart = index + 2
                    breakIndex = nil
                }
            }
            return result
        }

        private static func list(_ mailboxes: [IETF.RFC.`5322`.Mailbox]) -> String {
            mailboxes.map({ $0.description }).joined(separator: ", ")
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
