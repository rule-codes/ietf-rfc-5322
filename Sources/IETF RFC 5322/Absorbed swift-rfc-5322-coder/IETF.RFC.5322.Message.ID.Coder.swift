#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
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
            try IETF.RFC.`5322`.Message.ID.read(&input)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            guard output.isGenerable else { throw .notGenerable(output.description) }
            IETF.RFC.`5322`.Message.ID.serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.Message.ID {

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`5322`.Message.ID.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`5322`.Message.ID.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
