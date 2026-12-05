#if Coder
    import ASCII
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.DateTime.Fields.Zone {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Zone.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Zone.Error

        @Coder::Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, [Byte], Failure>
                & Serializing<[Byte], Buffer, Failure>
        {
            Coder::Coder(Input.self, Buffer.self) {
                IETF.RFC.`5322`.Whitespace.Coder(canonical: " ")
                Parser.Many(1..., Parser.First.Coder.Where { !IETF.RFC.`5322`.Whitespace.Coder<Input, Buffer>.isWhitespace($0) }, rejected: { _ in true })
            }
            .mapFailure { _ -> Failure in .malformed }
        }
    }
#endif
