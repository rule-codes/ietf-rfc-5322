#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_5322
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.5322.Header.Coder Tests` {

        @Test
        func `parses a header line and stops at the line break`() throws {
            var input = [Byte](utf8: "Subject: Hello World\r\nX-Next: 1")[...]
            let header = try IETF.RFC.`5322`.Header.coder.parse(&input)
            #expect(header.name == .subject)
            #expect(header.value == "Hello World")
            #expect(input == [Byte](utf8: "\r\nX-Next: 1")[...])
        }

        @Test
        func `unfolds a folded field body`() throws {
            var input = [Byte](utf8: "Subject: Hello\r\n World\r\n")[...]
            let header = try IETF.RFC.`5322`.Header.coder.parse(&input)
            #expect(header.value == "Hello World")
            #expect(input == [Byte](utf8: "\r\n")[...])
        }

        @Test
        func `rejects a line without a colon and restores the cursor`() {
            var input = [Byte](utf8: "Subject Hello\r\n")[...]
            #expect(throws: IETF.RFC.`5322`.Header.Error.self) {
                try IETF.RFC.`5322`.Header.coder.parse(&input)
            }
            #expect(input == [Byte](utf8: "Subject Hello\r\n")[...])
        }

        @Test
        func `a header name stops before the colon`() throws {
            var input = [Byte](utf8: "Content-Type: text/plain")[...]
            let name = try IETF.RFC.`5322`.Header.Name.coder.parse(&input)
            #expect(name.rawValue == "Content-Type")
            #expect(input == [Byte](utf8: ": text/plain")[...])
        }

        @Test
        func `round-trips through the canonical form`() throws {
            let header = try IETF.RFC.`5322`.Header(name: .init("X-Test"), value: .init("test value"))
            #expect(try type(of: header).coder.serialize(header) == [Byte](utf8: "X-Test: test value"))
            #expect(try type(of: IETF.RFC.`5322`.Header.Name("X-Test")).coder.serialize(IETF.RFC.`5322`.Header.Name("X-Test")) == [Byte](utf8: "X-Test"))
            #expect(try type(of: IETF.RFC.`5322`.Header.Value("test value")).coder.serialize(IETF.RFC.`5322`.Header.Value("test value")) == [Byte](utf8: "test value"))
        }

        @Test
        func `writing refuses a value that cannot be folded under 998 characters`() throws {
            let value = try IETF.RFC.`5322`.Header.Value(String(repeating: "a", count: 1200))
            let header = IETF.RFC.`5322`.Header(name: .subject, value: value)
            #expect(throws: IETF.RFC.`5322`.Header.Error.lineTooLong(.subject)) {
                try IETF.RFC.`5322`.Header.coder.serialize(header)
            }
        }

        @Test
        func `writing folds a long value with spaces into lines of at most 998 characters`() throws {
            let value = try IETF.RFC.`5322`.Header.Value(String(repeating: "word ", count: 239) + "words")
            let header = IETF.RFC.`5322`.Header(name: .subject, value: value)
            let bytes = try IETF.RFC.`5322`.Header.coder.serialize(header)
            let lines = bytes.split { $0.bitPattern == 0x0A }.map { $0.filter { $0.bitPattern != 0x0D }.count }
            #expect(value.description.count == 1200)
            #expect(lines.count > 1)
            #expect(lines.allSatisfy { $0 <= 998 })
            var input = bytes[...]
            #expect(try IETF.RFC.`5322`.Header.coder.parse(&input) == header)
        }
    }
#endif
