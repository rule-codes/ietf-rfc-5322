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

    extension IETF.RFC.`5322`.DateTime.Fields.DayOfWeek {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Error

        @Coder::Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, [Byte], Failure>
                & Serializing<[Byte], Buffer, Failure>
        {
            Coder::Coder(Input.self, Buffer.self) {
                Parser.Many(3...3, Parser.First.Coder.Where(IETF.RFC.`5322`.DateTime.Fields.isLetter), rejected: { _ in true })
                Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: ","))
                IETF.RFC.`5322`.Whitespace.Coder(canonical: " ")
            }
            .mapFailure { _ -> Failure in .malformed }
        }
    }
#endif
