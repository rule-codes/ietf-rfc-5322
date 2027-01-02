#if Coder
    public import Coder

    extension IETF.RFC.`5322`.Mailbox: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`5322`.Mailbox.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "RFC 5322 mailbox", text: text, reason: error)
            }
        }

        public var coded: Swift::String { description }
    }
#endif
