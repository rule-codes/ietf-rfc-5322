#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Header.Value {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`5322`.Header.Value.Coder {
        public typealias Output = IETF.RFC.`5322`.Header.Value

        public typealias Failure = IETF.RFC.`5322`.Header.Value.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            var bytes: [Byte] = []

            while true {
                let mark = input.checkpoint
                guard let byte = input.next() else { break }

                if byte.bitPattern == 0x0D, IETF.RFC.`5322`.Token.take(0x0A, from: &input) {
                    guard let next = IETF.RFC.`5322`.Token.peek(&input), next == 0x20 || next == 0x09 else {
                        input.seek(to: mark)
                        break
                    }
                    bytes.append(byte)
                    bytes.append(Byte(bitPattern: 0x0A))
                    continue
                }

                bytes.append(byte)
            }

            do throws(Failure) {
                return try IETF.RFC.`5322`.Header.Value(read: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            try output.requireGenerable()
            IETF.RFC.`5322`.Scan.append(output.description, into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.Header.Value.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`5322`.Header.Value.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
