#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Whitespace {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public let canonical: [Byte]

            public init(canonical: [Byte] = []) {
                self.canonical = canonical
            }
        }
    }

    extension IETF.RFC.`5322`.Whitespace.Coder {
        public typealias Output = Void

        public typealias Failure = Never

        public borrowing func parse(_ input: inout Input) {
            _ = IETF.RFC.`5322`.Whitespace.Folding.read(&input)
        }

        public borrowing func serialize(_ output: Void, into buffer: inout Buffer) {
            buffer.append(contentsOf: canonical)
        }

        public static func isWhitespace(_ byte: Byte) -> Bool {
            let code = byte.bitPattern
            return code == 0x20 || code == 0x09 || code == 0x0D || code == 0x0A
        }
    }

    extension IETF.RFC.`5322`.Whitespace.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`5322`.Whitespace.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
