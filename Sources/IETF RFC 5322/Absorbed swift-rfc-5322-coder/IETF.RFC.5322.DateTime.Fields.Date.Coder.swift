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

    extension IETF.RFC.`5322`.DateTime.Fields.Date {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Date.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Date.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, (Int, [Byte], Int), Failure>
                & Serializing<(Int, [Byte], Int), Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                ASCII.Decimal.Coder<Input, Buffer, Int>()
                IETF.RFC.`5322`.Whitespace.Coder(canonical: [Byte](utf8: " "))
                Repetition(3...3, operation: Coder::Coder.First.Where(IETF.RFC.`5322`.DateTime.Fields.isLetter))
                    .coder(
                        rejected: { _ in true },
                        failure: { _ in .right(.predicateFailed(expected: "repetition")) }
                    )
                IETF.RFC.`5322`.Whitespace.Coder(canonical: [Byte](utf8: " "))
                ASCII.Decimal.Coder<Input, Buffer, Int>()
            }
            .map(
                to: { ($0.first.first, $0.first.second, $0.second) },
                from: { .init(.init($0.0, $0.1), $0.2) }
            )
            .failure(map: { _ -> Failure in .malformed })
        }
    }
#endif
