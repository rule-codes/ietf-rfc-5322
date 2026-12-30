#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Header.Name {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`5322`.Header.Name.Coder {
        public typealias Output = IETF.RFC.`5322`.Header.Name

        public typealias Failure = IETF.RFC.`5322`.Header.Name.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = input.take(while: { byte in
                let code = byte.bitPattern
                return code != 0x3A && code != 0x0D && code != 0x0A
            })
            do throws(Failure) {
                return try IETF.RFC.`5322`.Header.Name(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`5322`.Scan.append(output.description, into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.Header.Name.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`5322`.Header.Name.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
