#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_5322
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.5322.Mailbox.Coder Tests` {

        @Test
        func `parses a bare address and stops at the list separator`() throws {
            var input = [Byte](utf8: "alice@example.com, bob@example.com")[...]
            let mailbox = try IETF.RFC.`5322`.Mailbox.coder.parse(&input)
            #expect(mailbox.address == "alice@example.com")
            #expect(mailbox.displayName == nil)
            #expect(input == [Byte](utf8: ", bob@example.com")[...])
        }

        @Test
        func `parses a quoted display name containing a comma`() throws {
            var input = [Byte](utf8: "\"Doe, John\" <john@example.com>\r\n")[...]
            let mailbox = try IETF.RFC.`5322`.Mailbox.coder.parse(&input)
            #expect(mailbox.displayName == "Doe, John")
            #expect(mailbox.address == "john@example.com")
            #expect(input == [Byte](utf8: "\r\n")[...])
        }

        @Test
        func `rejects an address without an at sign and restores the cursor`() {
            var input = [Byte](utf8: "john.example.com")[...]
            #expect(throws: IETF.RFC.`5322`.Mailbox.Error.missingAtSign) {
                try IETF.RFC.`5322`.Mailbox.coder.parse(&input)
            }
            #expect(input == [Byte](utf8: "john.example.com")[...])
        }

        @Test
        func `a local part stops at the at sign`() throws {
            var input = [Byte](utf8: "john.doe@example.com")[...]
            let localPart = try IETF.RFC.`5322`.Mailbox.LocalPart.coder.parse(&input)
            #expect(localPart.description == "john.doe")
            #expect(input == [Byte](utf8: "@example.com")[...])
        }

        @Test
        func `a quoted local part keeps its quotes`() throws {
            var input = [Byte](utf8: "\"john doe\"@example.com")[...]
            let localPart = try IETF.RFC.`5322`.Mailbox.LocalPart.coder.parse(&input)
            #expect(localPart.description == "\"john doe\"")
            #expect(input == [Byte](utf8: "@example.com")[...])
        }

        @Test
        func `round-trips through the canonical form`() throws {
            let mailbox = try IETF.RFC.`5322`.Mailbox("\"Doe, John\" <john@example.com>")
            #expect(try type(of: mailbox).coder.serialize(mailbox) == [Byte](utf8: "\"Doe, John\" <john@example.com>"))
            #expect(try type(of: mailbox.localPart).coder.serialize(mailbox.localPart) == [Byte](utf8: "john"))
        }
    }
#endif
