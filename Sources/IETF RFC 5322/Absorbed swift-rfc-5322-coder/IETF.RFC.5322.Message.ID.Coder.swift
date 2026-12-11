#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Message.ID {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.Message.ID.Coder {

        public typealias Output = IETF.RFC.`5322`.Message.ID

        public typealias Failure = IETF.RFC.`5322`.Message.ID.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let parts: ([Byte], [Byte])
            do throws(IETF.RFC.`5322`.Message.ID.Parts.Error) {
                parts = try IETF.RFC.`5322`.Message.ID.Parts.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .missingAtSign("\(error)")
            }
            do throws(Failure) {
                let bytes = [Byte](utf8: "<") + parts.0 + [Byte](utf8: "@") + parts.1 + [Byte](utf8: ">")
                return try IETF.RFC.`5322`.Message.ID(String(decoding: bytes, as: UTF8.self))
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`5322`.Message.ID.serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.Message.ID {

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }
#endif
