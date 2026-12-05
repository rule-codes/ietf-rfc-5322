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

    extension IETF.RFC.`5322`.DateTime.Fields.Date {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Date.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Date.Error

        @Coder::Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, (Int, [Byte], Int), Failure>
                & Serializing<(Int, [Byte], Int), Buffer, Failure>
        {
            Coder::Coder(Input.self, Buffer.self) {
                ASCII.Decimal.Coder<Input, Buffer, Int>()
                IETF.RFC.`5322`.Whitespace.Coder(canonical: " ")
                Parser.Many(3...3, Parser.First.Coder.Where(IETF.RFC.`5322`.DateTime.Fields.isLetter), rejected: { _ in true })
                IETF.RFC.`5322`.Whitespace.Coder(canonical: " ")
                ASCII.Decimal.Coder<Input, Buffer, Int>()
            }
            .map(
                to: { ($0.first.first, $0.first.second, $0.second) },
                from: { .init(.init($0.0, $0.1), $0.2) }
            )
            .mapFailure { _ -> Failure in .malformed }
        }
    }
#endif
