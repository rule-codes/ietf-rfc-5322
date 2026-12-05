#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Message.ID.Parts {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.Message.ID.Parts.Coder {

        public typealias Failure = IETF.RFC.`5322`.Message.ID.Parts.Error

        @Coder::Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, ([Byte], [Byte]), Failure>
                & Serializing<([Byte], [Byte]), Buffer, Failure>
        {
            Coder::Coder(Input.self, Buffer.self) {
                Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: "<"))
                Parser.Many(1..., Parser.First.Coder.Where { $0.bitPattern != 0x40 && $0.bitPattern != 0x3E }, rejected: { _ in true })
                Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: "@"))
                Parser.Many(1..., Parser.First.Coder.Where { $0.bitPattern != 0x3E }, rejected: { _ in true })
                Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: ">"))
            }
            .map(to: { ($0.first, $0.second) }, from: { .init($0.0, $0.1) })
            .mapFailure { failure -> Failure in
                switch failure {
                case .left(.left(.left(.left))): .expectedOpenAngle
                case .left(.left(.left(.right))): .expectedAtSign
                case .left(.left(.right)): .expectedAtSign
                case .left(.right): .expectedCloseAngle
                case .right: .expectedCloseAngle
                }
            }
        }
    }
#endif
