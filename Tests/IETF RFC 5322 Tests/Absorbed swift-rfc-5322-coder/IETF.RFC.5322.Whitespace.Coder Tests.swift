#if Coder
    import Byte
    import Coder
    import IETF_RFC_5322
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.5322.Whitespace.Coder Tests` {

        @Test
        func `parsing takes folding white space and leaves the rest`() {
            var input = [Byte](utf8: " \r\n\t x")[...]
            IETF.RFC.`5322`.Whitespace.Coder<ArraySlice<Byte>, [Byte]>().parse(&input)
            #expect(input == [Byte](utf8: "x")[...])
        }

        @Test
        func `serializing writes the canonical white space`() {
            var buffer = [Byte](utf8: "a")
            IETF.RFC.`5322`.Whitespace.Coder<ArraySlice<Byte>, [Byte]>(canonical: [Byte](utf8: " ")).serialize(
                (),
                into: &buffer
            )
            #expect(buffer == [Byte](utf8: "a "))
        }

        @Test(arguments: [(" ", true), ("\t", true), ("\r", true), ("\n", true), ("a", false)])
        func `white space is space, tab, CR and LF`(_ text: String, _ expected: Bool) {
            let found = [Byte](utf8: text).map(IETF.RFC.`5322`.Whitespace.Coder<ArraySlice<Byte>, [Byte]>.isWhitespace)
            #expect(found == [expected])
        }
    }
#endif
