#if Coder
    import ASCII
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

        static let faults: [(String, IETF.RFC.`5322`.Header.Error)] = [
            ("Subject\r\n", .invalidFormat("Subject", reason: "Missing colon separator")),
            (": x", .invalidName(.empty)),
            ("X: é", .invalidValue(.nonASCII(" é"))),
        ]

        @Test(arguments: faults)
        func `a line that is no header is refused with its fault and nothing is taken`(
            _ text: String,
            _ error: IETF.RFC.`5322`.Header.Error
        ) {
            var input = [Byte](utf8: text)[...]
            #expect(throws: error) { try IETF.RFC.`5322`.Header.coder.parse(&input) }
            #expect(input == [Byte](utf8: text)[...])
        }

        @Test
        func `a name or a value that is refused takes nothing`() {
            var name = [Byte](utf8: "a b: x")[...]
            #expect(throws: IETF.RFC.`5322`.Header.Name.Error.self) {
                try IETF.RFC.`5322`.Header.Name.coder.parse(&name)
            }
            #expect(name == [Byte](utf8: "a b: x")[...])
            var value = [Byte](utf8: "é\r\n")[...]
            #expect(throws: IETF.RFC.`5322`.Header.Value.Error.nonASCII("é")) {
                try IETF.RFC.`5322`.Header.Value.coder.parse(&value)
            }
            #expect(value == [Byte](utf8: "é\r\n")[...])
        }

        @Test
        func `a name writes the same ASCII codes and bytes`() {
            var codes: [ASCII.Code] = []
            IETF.RFC.`5322`.Header.Name.serialize(.messageId, into: &codes)
            var bytes: [Byte] = []
            IETF.RFC.`5322`.Header.Name.serialize(.messageId, into: &bytes)
            #expect(codes.map(\.underlying) == Array("Message-ID".utf8))
            #expect(bytes == [Byte](utf8: "Message-ID"))
        }

        @Test
        func `the value coder refuses what may not be written and keeps a lone return`() throws {
            let obsolete = try IETF.RFC.`5322`.Header("X: a\u{1}").value
            #expect(throws: IETF.RFC.`5322`.Header.Value.Error.self) {
                try IETF.RFC.`5322`.Header.Value.coder.serialize(obsolete)
            }
            var input = [Byte](utf8: "a\rb\r\n")[...]
            #expect(try IETF.RFC.`5322`.Header.Value.coder.parse(&input).rawValue == "a\rb")
            #expect(input == [Byte](utf8: "\r\n")[...])
        }

        static let words = String(repeating: "aaaa ", count: 14)

        static let first = "a " + String(repeating: "b", count: 74) + ","

        static let folds: [(String, [String])] = [
            ("one, aaa " + String(repeating: "b", count: 90), ["To: one,", " aaa", " " + String(repeating: "b", count: 90)]),
            (first + " c", ["To:", " " + first, " c"]),
            ("b" + first + " c", ["To: ba", " " + first.dropFirst(2) + " c"]),
            ("one, " + words + "b, c", ["To: one,", " " + words + "b, c"]),
            ("(on, " + words + "b), c", ["To: (on, " + words.dropLast(), " b), c"]),
            ("((), " + words + "b), c", ["To: ((), " + words.dropLast(), " b), c"]),
            ("(\\), " + words + "b), c", ["To: (\\), " + words.dropLast(), " b), c"]),
            ("[on, " + words + "b], c", ["To: [on, " + words.dropLast(), " b], c"]),
            ("[\\], " + words + "b], c", ["To: [\\], " + words.dropLast(), " b], c"]),
            ("\"\\\", " + words + "b\", c", ["To: \"\\\", " + words.dropLast(), " b\", c"]),
            ("\"(\", " + words + "b, c", ["To: \"(\",", " " + words + "b, c"]),
            ("(\"), " + words + "b, c", ["To: (\"),", " " + words + "b, c"]),
            ("[(\"], " + words + "b, c", ["To: [(\"],", " " + words + "b, c"]),
            ("([), " + words + "b, c", ["To: ([),", " " + words + "b, c"]),
            ("\\\"a, " + words + "b\", c", ["To: \\\"a, " + words.dropLast(), " b\", c"]),
            ("a), " + words + "b, c", ["To: a),", " " + words + "b, c"]),
        ]

        @Test(arguments: folds)
        func `an address field folds after a comma outside quotes, comments and literals`(
            _ value: String,
            _ lines: [String]
        ) throws {
            let header = try IETF.RFC.`5322`.Header(name: .to, value: .init(value))
            let bytes = try IETF.RFC.`5322`.Header.coder.serialize(header)
            #expect(String(decoding: bytes.map(\.bitPattern), as: UTF8.self) == lines.joined(separator: "\r\n"))
        }

        @Test
        func `a line of 78 characters stays whole and one of 79 folds`() throws {
            func lines(_ count: Int) throws -> Int {
                let text = "a " + String(repeating: "b", count: count - "Subject: a ".utf8.count)
                let header = try IETF.RFC.`5322`.Header(name: .subject, value: .init(text))
                return try IETF.RFC.`5322`.Header.coder.serialize(header).split { $0.bitPattern == 0x0A }.count
            }
            #expect(try lines(78) == 1)
            #expect(try lines(79) == 2)
        }

        @Test
        func `a word of 989 characters stays beside its name, one of 990 to 997 moves below it, and a longer one is refused`() throws {
            func written(_ count: Int) throws -> [Byte] {
                let value = try IETF.RFC.`5322`.Header.Value(String(repeating: "a", count: count))
                return try IETF.RFC.`5322`.Header.coder.serialize(.init(name: .subject, value: value))
            }
            #expect(try written(989).starts(with: [Byte](utf8: "Subject: a")))
            #expect(try written(990).starts(with: [Byte](utf8: "Subject:\r\n a")))
            #expect(try written(997).count == 1_008)
            #expect(throws: IETF.RFC.`5322`.Header.Error.lineTooLong(.subject)) { try written(998) }
        }
    }
#endif
