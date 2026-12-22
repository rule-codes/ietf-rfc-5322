#if Coder
    import Byte
    import IETF_RFC_5322
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.5322.Message.ID.Parts.Coder Tests` {

        @Test
        func `the two sides of an identifier are written back as they were read`() throws {
            var input = [Byte](utf8: "<local@example.com>")[...]
            let coder = IETF.RFC.`5322`.Message.ID.Parts.Coder<ArraySlice<Byte>, [Byte]>()
            let parts = try coder.parse(&input)
            var buffer: [Byte] = []
            try coder.serialize(parts, into: &buffer)

            #expect(buffer == [Byte](utf8: "<local@example.com>"))
        }

        @Test(arguments: [
            ("local@example.com>", IETF.RFC.`5322`.Message.ID.Parts.Error.expectedOpenAngle),
            ("<@example.com>", .expectedAtSign),
            ("<local>", .expectedAtSign),
            ("<local@>", .expectedCloseAngle),
            ("<local@example.com", .expectedCloseAngle),
        ])
        func `a missing piece is named`(
            _ text: String,
            _ expected: IETF.RFC.`5322`.Message.ID.Parts.Error
        ) {
            var input = [Byte](utf8: text)[...]
            let coder = IETF.RFC.`5322`.Message.ID.Parts.Coder<ArraySlice<Byte>, [Byte]>()

            #expect(throws: expected) {
                try coder.parse(&input)
            }
        }
    }
#endif
