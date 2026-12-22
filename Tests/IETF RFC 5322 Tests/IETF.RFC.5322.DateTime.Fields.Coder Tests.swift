#if Coder
    import Byte
    import IETF_RFC_5322
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.5322.DateTime.Fields.Coder Tests` {

        @Test(arguments: [
            "Tue, 15 Nov 1994 08:12:31 +0000",
            "15 Nov 1994 08:05 EST",
        ])
        func `the fields of a date-time are written back as they were read`(_ text: String) throws {
            var input = [Byte](utf8: text)[...]
            let coder = IETF.RFC.`5322`.DateTime.Fields.Coder<ArraySlice<Byte>, [Byte]>()
            let fields = try coder.parse(&input)
            var buffer: [Byte] = []
            try coder.serialize(fields, into: &buffer)

            #expect(buffer == [Byte](utf8: text))
        }

        @Test(arguments: [
            ("", IETF.RFC.`5322`.DateTime.Fields.Error.expectedDate),
            ("Tu, 15 Nov 1994 08:12:31 +0000", .expectedDate),
            ("15 No 1994 08:12:31 +0000", .expectedDate),
            ("15 Nov 1994 08 +0000", .expectedTime),
            ("15 Nov 1994 :12 +0000", .expectedTime),
            ("15 Nov 1994 08: +0000", .expectedTime),
            ("15 Nov 1994 08:12: +0000", .expectedTime),
            ("15 Nov 1994 08:12:31 ", .expectedZone),
        ])
        func `a field that does not read names itself`(
            _ text: String,
            _ expected: IETF.RFC.`5322`.DateTime.Fields.Error
        ) {
            var input = [Byte](utf8: text)[...]
            let coder = IETF.RFC.`5322`.DateTime.Fields.Coder<ArraySlice<Byte>, [Byte]>()

            #expect(throws: expected) {
                try coder.parse(&input)
            }
        }
    }
#endif
