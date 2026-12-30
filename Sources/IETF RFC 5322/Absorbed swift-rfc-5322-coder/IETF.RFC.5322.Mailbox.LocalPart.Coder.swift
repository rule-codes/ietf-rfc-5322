#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Mailbox.LocalPart {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`5322`.Mailbox.LocalPart.Coder {
        public typealias Output = IETF.RFC.`5322`.Mailbox.LocalPart

        public typealias Failure = IETF.RFC.`5322`.Mailbox.LocalPart.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            try IETF.RFC.`5322`.Mailbox.LocalPart.read(&input)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`5322`.Scan.append(output.description, into: &buffer)
        }
    }

    extension IETF.RFC.`5322`.Mailbox.LocalPart.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`5322`.Mailbox.LocalPart.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
