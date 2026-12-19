#if Coder
    import ASCII
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Repetition
    import Cardinal
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.DateTime.Fields.DayOfWeek {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, [Byte], Failure>
                & Serializing<[Byte], Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                Repetition(3...3, operation: Coder::Coder.First.Where(IETF.RFC.`5322`.DateTime.Fields.isLetter))
                    .coder(
                        rejected: { _ in true },
                        failure: { _ in .right(.predicateFailed(expected: "repetition")) }
                    )
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: ","))
                IETF.RFC.`5322`.Whitespace.Coder(canonical: [Byte](utf8: " "))
            }
            .failure(map: { _ -> Failure in .malformed })
        }
    }
#endif
