#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`5322`.DateTime {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Coder {

        public typealias Output = IETF.RFC.`5322`.DateTime

        public typealias Failure = IETF.RFC.`5322`.DateTime.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            do throws(Failure) {
                return try Output.read(&input)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`5322`.DateTime.serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`5322`.DateTime.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`5322`.DateTime.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
