#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_5322
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.5322.DateTime.Coder Tests` {
    }

    @Suite
    struct `IETF.RFC.5322.Message.ID.Coder Tests` {
    }

    extension `IETF.RFC.5322.DateTime.Coder Tests` {

        @Test
        func `parses a full date-time and stops after the zone`() throws {
            var input = [Byte](utf8: "Tue, 15 Nov 1994 08:12:31 +0000\r\nNext")[...]
            let date = try IETF.RFC.`5322`.DateTime.coder.parse(&input)
            #expect(date.components.year == 1994)
            #expect(date.components.month == 11)
            #expect(date.components.day == 15)
            #expect(date.components.hour == 8)
            #expect(date.components.minute == 12)
            #expect(date.components.second == 31)
            #expect(date.timezoneOffsetSeconds == 0)
            #expect(input.first == Byte(bitPattern: 0x0D))
        }

        @Test
        func `reads an obsolete zone name as its offset`() throws {
            var input = [Byte](utf8: "Tue, 15 Nov 1994 08:12:31 EST")[...]
            let date = try IETF.RFC.`5322`.DateTime.coder.parse(&input)
            #expect(date.timezoneOffsetSeconds == -18000)
        }

        @Test(.tags(.`rule time`, .`rule time-of-day`, .`rule hour`, .`rule minute`, .`rule second`))
        func `accepts a missing day of week and seconds`() throws {
            var input = [Byte](utf8: "15 Nov 1994 08:12 +0200")[...]
            let date = try IETF.RFC.`5322`.DateTime.coder.parse(&input)
            #expect(date.components.second == 0)
            #expect(date.timezoneOffsetSeconds == 7200)
        }

        @Test
        func `rejects a mismatching day of week and restores the cursor`() {
            var input = [Byte](utf8: "Mon, 15 Nov 1994 08:12:31 +0000")[...]
            #expect(throws: IETF.RFC.`5322`.DateTime.Error.weekdayMismatch(expected: "Mon", actual: "Tue")) {
                try IETF.RFC.`5322`.DateTime.coder.parse(&input)
            }
            #expect(input.count == 31)
        }

        @Test
        func `rejects a malformed time`() {
            var input = [Byte](utf8: "15 Nov 1994 08-12 +0000")[...]
            #expect(throws: IETF.RFC.`5322`.DateTime.Error.self) {
                try IETF.RFC.`5322`.DateTime.coder.parse(&input)
            }
        }

        @Test
        func `round-trips through its canonical form`() throws {
            let text = "Tue, 15 Nov 1994 08:12:31 +0000"
            let date = try IETF.RFC.`5322`.DateTime(text)
            #expect(try type(of: date).coder.serialize(date) == [Byte](utf8: text))
        }
    }

    extension `IETF.RFC.5322.Message.ID.Coder Tests` {

        @Test
        func `parses an angle-addressed identifier`() throws {
            var input = [Byte](utf8: "<abc.123@example.com> rest")[...]
            let id = try IETF.RFC.`5322`.Message.ID.coder.parse(&input)
            #expect(id.description == "<abc.123@example.com>")
            #expect(input == [Byte](utf8: "rest")[...])
        }

        @Test
        func `rejects a missing at sign`() {
            var input = [Byte](utf8: "<abc>")[...]
            #expect(throws: IETF.RFC.`5322`.Message.ID.Error.self) {
                try IETF.RFC.`5322`.Message.ID.coder.parse(&input)
            }
            #expect(input.count == 5)
        }

        @Test
        func `round-trips`() throws {
            let id = try IETF.RFC.`5322`.Message.ID("<abc@example.com>")
            #expect(try type(of: id).coder.serialize(id) == [Byte](utf8: "<abc@example.com>"))
        }
    }
#endif
#if Coder
    extension `IETF.RFC.5322.DateTime.Coder Tests` {

        @Test(arguments: [
            "Fri, 21 Nov 1997 09(comment):   55  :  06 -0600 (CST)",
            "Fri,\r\n 21 Nov 97 09:55:06 cst",
        ])
        func `reads what the initializer reads, the closing comment included`(_ text: String) throws {
            var input = [Byte](utf8: text)[...]
            let date = try IETF.RFC.`5322`.DateTime.coder.parse(&input)
            #expect(try date == IETF.RFC.`5322`.DateTime(text))
            #expect(input.isEmpty)
        }
    }
#endif
