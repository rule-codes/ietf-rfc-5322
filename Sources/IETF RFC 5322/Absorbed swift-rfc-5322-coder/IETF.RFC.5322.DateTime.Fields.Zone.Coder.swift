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

    extension IETF.RFC.`5322`.DateTime.Fields.Zone {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Zone.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Zone.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, [Byte], Failure>
                & Serializing<[Byte], Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`5322`.Whitespace.Coder(canonical: [Byte](utf8: " "))
                Repetition(1..., operation: Coder::Coder.First.Where { !IETF.RFC.`5322`.Whitespace.Coder<Input, Buffer>.isWhitespace($0) })
                    .coder(
                        rejected: { _ in true },
                        failure: { _ in .right(.predicateFailed(expected: "repetition")) }
                    )
            }
            .failure(map: { _ -> Failure in .malformed })
        }
    }
#endif
