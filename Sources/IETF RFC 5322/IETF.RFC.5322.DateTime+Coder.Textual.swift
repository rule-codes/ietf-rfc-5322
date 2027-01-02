#if Coder
    import Byte
    public import Coder
    import Cursor

    extension IETF.RFC.`5322`.DateTime: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                var input = ArraySlice([Byte](bitPatterns: text.utf8))
                self = try Self.read(&input)
            } catch {
                throw Coder::Coder.Refusal(expected: "RFC 5322 date-time", text: text, reason: error)
            }
        }

        public var coded: Swift::String { description }
    }
#endif
