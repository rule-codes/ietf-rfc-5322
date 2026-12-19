#if Coder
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

    extension IETF.RFC.`5322`.Message.ID.Parts {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.Message.ID.Parts.Coder {

        public typealias Failure = IETF.RFC.`5322`.Message.ID.Parts.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, ([Byte], [Byte]), Failure>
                & Serializing<([Byte], [Byte]), Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: "<"))
                Repetition(1..., operation: Coder::Coder.First.Where { $0.bitPattern != 0x40 && $0.bitPattern != 0x3E })
                    .coder(
                        rejected: { _ in true },
                        failure: { _ in .right(.predicateFailed(expected: "repetition")) }
                    )
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: "@"))
                Repetition(1..., operation: Coder::Coder.First.Where { $0.bitPattern != 0x3E })
                    .coder(
                        rejected: { _ in true },
                        failure: { _ in .right(.predicateFailed(expected: "repetition")) }
                    )
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: ">"))
            }
            .map(to: { ($0.first, $0.second) }, from: { .init($0.0, $0.1) })
            .failure(map: { failure -> Failure in
                switch failure {
                case .left(.left(.left(.left))): .expectedOpenAngle
                case .left(.left(.left(.right))): .expectedAtSign
                case .left(.left(.right)): .expectedAtSign
                case .left(.right): .expectedCloseAngle
                case .right: .expectedCloseAngle
                }
            })
        }
    }
#endif
