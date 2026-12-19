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

    extension IETF.RFC.`5322`.DateTime.Fields.Time {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Time.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Time.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, (Int, Int, Int?), Failure>
                & Serializing<(Int, Int, Int?), Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`5322`.Whitespace.Coder(canonical: [Byte](utf8: " "))
                ASCII.Decimal.Coder<Input, Buffer, Int>()
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: ":"))
                ASCII.Decimal.Coder<Input, Buffer, Int>()
                Coder::Coder.Choice.Optional(
                    Coder::Coder.Witness(Input.self, Buffer.self) {
                        Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: ":"))
                        ASCII.Decimal.Coder<Input, Buffer, Int>()
                    },
                    rejected: { failure in
                        if case .left = failure { return true }
                        return false
                    }
                )
            }
            .map(
                to: { ($0.first.first, $0.first.second, $0.second) },
                from: { .init(.init($0.0, $0.1), $0.2) }
            )
            .failure(map: { _ -> Failure in .malformed })
        }
    }
#endif
