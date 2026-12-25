#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        @Test
        func `Parsing and serializing headers, mailboxes and dates`() throws {
            let subject = [Byte](utf8: "Subject: Hello")
            let date = [Byte](utf8: "Fri, 21 Nov 1997 09:55:06 -0600")
            let address = [Byte](utf8: "john@example.com")
            let local = [Byte](utf8: "john")
            let identifier = [Byte](utf8: "<a1@example.com>")
            let text = "john@example.com"
            let header = try IETF.RFC.`5322`.Header(ascii: subject)
            let name = [Byte](utf8: "Subject")
            let value = [Byte](utf8: "Hello")
            let dateError = IETF.RFC.`5322`.DateTime.Error.invalidDay("32")
            let componentsError = IETF.RFC.`5322`.DateTime.Components.Error.hourOutOfRange(25)
            let mailboxError = IETF.RFC.`5322`.Mailbox.Error.missingAtSign
            let localPartError = IETF.RFC.`5322`.Mailbox.LocalPart.Error.consecutiveDots
            var target = ""
            target.reserveCapacity(256)
            // CEILING: The name owns its text.
            Self.record("IETF.RFC.`5322`.Header.Name.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header.Name(ascii: name)) } catch {}
            }
            // CEILING: The value owns its text.
            Self.record("IETF.RFC.`5322`.Header.Value.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header.Value(ascii: value)) } catch {}
            }
            Self.record("IETF.RFC.`5322`.DateTime.Error.write(to:)", expected: 0) {
                target.removeAll(keepingCapacity: true)
                dateError.write(to: &target)
                Benchmark.consume(target.utf8.count)
            }
            Self.record("IETF.RFC.`5322`.DateTime.Components.Error.write(to:)", expected: 0) {
                target.removeAll(keepingCapacity: true)
                componentsError.write(to: &target)
                Benchmark.consume(target.utf8.count)
            }
            Self.record("IETF.RFC.`5322`.Mailbox.Error.write(to:)", expected: 0) {
                target.removeAll(keepingCapacity: true)
                mailboxError.write(to: &target)
                Benchmark.consume(target.utf8.count)
            }
            Self.record("IETF.RFC.`5322`.Mailbox.LocalPart.Error.write(to:)", expected: 0) {
                target.removeAll(keepingCapacity: true)
                localPartError.write(to: &target)
                Benchmark.consume(target.utf8.count)
            }
            var bytes: [Byte] = []
            bytes.reserveCapacity(256)
            var codes: [ASCII.Code] = []
            codes.reserveCapacity(256)
            // CEILING: The folded line is built in one array, after the value is checked.
            Self.record("IETF.RFC.`5322`.Header.Coder.serialize(_: Output, into: inout Buffer)", expected: 2) {
                bytes.removeAll(keepingCapacity: true)
                do { try IETF.RFC.`5322`.Header.coder.serialize(header, into: &bytes) } catch {}
                Benchmark.consume(bytes.count)
            }
            Self.record("IETF.RFC.`5322`.Header.Name.serialize(_: IETF.RFC.`5322`.Header.Name, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 0) {
                bytes.removeAll(keepingCapacity: true)
                IETF.RFC.`5322`.Header.Name.serialize(header.name, into: &bytes)
                Benchmark.consume(bytes.count)
            }
            Self.record("IETF.RFC.`5322`.Header.Name.serialize(_: IETF.RFC.`5322`.Header.Name, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 0)
            {
                codes.removeAll(keepingCapacity: true)
                IETF.RFC.`5322`.Header.Name.serialize(header.name, into: &codes)
                Benchmark.consume(codes.count)
            }
            // CEILING: The name is copied out of the bytes, and the header owns it.
            Self.record("IETF.RFC.`5322`.Header.init(ascii:)", expected: 2) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header(ascii: subject)) } catch {}
            }
            // CEILING: The headers are one array.
            Self.record("IETF.RFC.`5322`.Headers.init(dictionaryLiteral:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`5322`.Headers(dictionaryLiteral: (header.name, header.value)))
            }
            // CEILING: Each part of the date is collected in an array of bytes before it is read.
            Self.record("IETF.RFC.`5322`.DateTime.init(ascii:)", expected: 14) {
                do { Benchmark.consume(try IETF.RFC.`5322`.DateTime(ascii: date)) } catch {}
            }
            Self.record("IETF.RFC.`5322`.DateTime.init(secondsSinceEpoch:timezoneOffsetSeconds:localOffset:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 880_127_706, timezoneOffsetSeconds: -21_600))
            }
            Self.record("IETF.RFC.`5322`.DateTime.init(year:month:day:hour:minute:second:timezoneOffsetSeconds:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try IETF.RFC.`5322`.DateTime(
                            year: 1997,
                            month: 11,
                            day: 21,
                            hour: 9,
                            minute: 55,
                            second: 6,
                            timezoneOffsetSeconds: -21_600
                        )
                    )
                } catch {}
            }
            // CEILING: The bytes are copied, and the mailbox owns its parts.
            Self.record("IETF.RFC.`5322`.Mailbox.init(ascii:)", expected: 4) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox(ascii: address)) } catch {}
            }
            // CEILING: The text is copied into bytes, and the mailbox owns its parts.
            Self.record("IETF.RFC.`5322`.Mailbox.init(rawValue:)", expected: 5) {
                Benchmark.consume(IETF.RFC.`5322`.Mailbox(rawValue: text))
            }
            Self.record("IETF.RFC.`5322`.Mailbox.LocalPart.init(ascii:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox.LocalPart(ascii: local)) } catch {}
            }
            // CEILING: The bytes are copied into one array.
            Self.record("IETF.RFC.`5322`.Message.ID.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message.ID(ascii: identifier)) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `An address is parsed from text`() throws {
            let text = "john@example.com"
            Self.record("IETF.RFC.`5322`.Address.init(_:)", expected: 5) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Address(text)) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `An address list is parsed from text`() throws {
            let list = "john@example.com, jane@example.com"
            Self.record("IETF.RFC.`5322`.Address.List.init(_: some StringProtocol)", expected: 13) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Address.List(list)) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A group is parsed from text`() throws {
            let group = "team: john@example.com, jane@example.com;"
            Self.record("IETF.RFC.`5322`.Group.init(_:)", expected: 14) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Group(group)) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A mailbox is parsed from text`() throws {
            let named = "John Doe <john@example.com>"
            Self.record("IETF.RFC.`5322`.Mailbox.init(_:)", expected: 7) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox(named)) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A mailbox list is parsed from text`() throws {
            let list = "john@example.com, jane@example.com"
            Self.record("IETF.RFC.`5322`.Mailbox.List.init(_: some StringProtocol)", expected: 13) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox.List(list)) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A local part is parsed from text`() throws {
            Self.record("IETF.RFC.`5322`.Mailbox.LocalPart.init(_:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox.LocalPart("john.doe")) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A domain is parsed from text`() throws {
            Self.record("IETF.RFC.`5322`.Domain.init(_: some StringProtocol)", expected: 2) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Domain("example.com")) } catch {}
            }
        }

        // CEILING: The atoms are split into an array to check each one.
        @Test
        func `A dot atom is read from text`() throws {
            Self.record("IETF.RFC.`5322`.DotAtom.init(_:)", expected: 4) {
                do { Benchmark.consume(try IETF.RFC.`5322`.DotAtom("john.doe")) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A header is parsed from text`() throws {
            Self.record("IETF.RFC.`5322`.Header.init(_:)", expected: 3) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header("Subject: Hello")) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A message identifier is parsed from text`() throws {
            Self.record("IETF.RFC.`5322`.Message.ID.init(_:)", expected: 2) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message.ID("<a1@example.com>")) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `An identifier list is parsed from text`() throws {
            Self.record("IETF.RFC.`5322`.Message.ID.List.init(_: some StringProtocol)", expected: 6) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message.ID.List("<a1@example.com> <a2@example.com>")) } catch {}
            }
        }

        // CEILING: The parser reads an array of bytes, so the text is copied into one, and each part found is kept.
        @Test
        func `A date is parsed from text`() throws {
            let dateText = "Fri, 21 Nov 1997 09:55:06 -0600"
            Self.record("IETF.RFC.`5322`.DateTime.init(_:)", expected: 15) {
                do { Benchmark.consume(try IETF.RFC.`5322`.DateTime(dateText)) } catch {}
            }
        }

        @Test
        func `A leap second follows the last second of a month`() throws {
            let newYearsEve = try IETF.RFC.`5322`.DateTime(year: 2016, month: 12, day: 31, hour: 23, minute: 59, second: 59)
            Self.record("IETF.RFC.`5322`.DateTime.init(leapSecondAfter:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`5322`.DateTime(leapSecondAfter: newYearsEve)) } catch {}
            }
        }

        // CEILING: The description is one string, and the empty buffer makes its storage.
        @Test
        func `A date is written as bytes`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            Self.record("IETF.RFC.`5322`.DateTime.serialize(_: IETF.RFC.`5322`.DateTime, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 2) {
                var buffer: [Byte] = []
                IETF.RFC.`5322`.DateTime.serialize(dateTime, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        // CEILING: The description is one string, and the empty buffer makes its storage.
        @Test
        func `A date is written as ASCII codes`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            Self.record("IETF.RFC.`5322`.DateTime.serialize(_: IETF.RFC.`5322`.DateTime, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 2) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`5322`.DateTime.serialize(dateTime, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        // CEILING: The result holds each field and the body as arrays of bytes.
        @Test
        func `A raw message splits its bytes`() throws {
            let wire = [Byte](utf8: "From: john@example.com\r\nDate: Fri, 21 Nov 1997 09:55:06 -0600\r\nSubject: Hello\r\n\r\nHi\r\n")
            Self.record("IETF.RFC.`5322`.Message.Raw.init(_:)", expected: 10) {
                Benchmark.consume(IETF.RFC.`5322`.Message.Raw(wire))
            }
        }

        // CEILING: Every field of the result owns its text.
        @Test
        func `A message is read from bytes`() throws {
            let wire = [Byte](utf8: "From: john@example.com\r\nDate: Fri, 21 Nov 1997 09:55:06 -0600\r\nSubject: Hello\r\n\r\nHi\r\n")
            Self.record("IETF.RFC.`5322`.Message.init(ascii:)", expected: 43) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message(ascii: wire)) } catch {}
            }
        }

        // CEILING: Validation writes each field to check that it can be generated.
        @Test
        func `A message is made and validated`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            let originator = try IETF.RFC.`5322`.Message.Originator(from: IETF.RFC.`5322`.Address.List("john@example.com"))
            Self.record(
                "IETF.RFC.`5322`.Message.init(originator:replyTo:destination:date:subject:messageId:inReplyTo:references:comments:keywords:additionalHeaders:blocks:bccCopy:body:)",
                expected: 7
            ) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message(originator: originator, date: dateTime, subject: "Hello")) } catch {}
            }
        }

        // CEILING: The reply holds its own lists of addresses and identifiers.
        @Test
        func `A reply is derived from its parent`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            let originator = try IETF.RFC.`5322`.Message.Originator(from: IETF.RFC.`5322`.Address.List("john@example.com"))
            let message = try IETF.RFC.`5322`.Message(originator: originator, date: dateTime, subject: "Hello")
            let parents = [message]
            Self.record("IETF.RFC.`5322`.Message.Reply.init(answering:)", expected: 6) {
                Benchmark.consume(IETF.RFC.`5322`.Message.Reply(answering: parents))
            }
        }

        // CEILING: Each field is written as a string, folded in its own array and appended.
        @Test
        func `A message is written as bytes`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            let originator = try IETF.RFC.`5322`.Message.Originator(from: IETF.RFC.`5322`.Address.List("john@example.com"))
            let message = try IETF.RFC.`5322`.Message(originator: originator, date: dateTime, subject: "Hello")
            Self.record("IETF.RFC.`5322`.Message.serialize(_: IETF.RFC.`5322`.Message, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 11) {
                var buffer: [Byte] = []
                IETF.RFC.`5322`.Message.serialize(message, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        // CEILING: The bytes are written first, then mapped into one array of codes.
        @Test
        func `A message is written as ASCII codes`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            let originator = try IETF.RFC.`5322`.Message.Originator(from: IETF.RFC.`5322`.Address.List("john@example.com"))
            let message = try IETF.RFC.`5322`.Message(originator: originator, date: dateTime, subject: "Hello")
            Self.record("IETF.RFC.`5322`.Message.serialize(_: IETF.RFC.`5322`.Message, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 15) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`5322`.Message.serialize(message, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        // CEILING: The message is written as bytes, then copied into one string.
        @Test
        func `A message is described`() throws {
            let dateTime = try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600")
            let originator = try IETF.RFC.`5322`.Message.Originator(from: IETF.RFC.`5322`.Address.List("john@example.com"))
            let message = try IETF.RFC.`5322`.Message(originator: originator, date: dateTime, subject: "Hello")
            Self.record("IETF.RFC.`5322`.Message.description", expected: 12) {
                Benchmark.consume(message.description)
            }
        }

        @Test
        func `A header is read at its position`() {
            let headers: IETF.RFC.`5322`.Headers = [IETF.RFC.`5322`.Header(name: .subject, value: 1)]
            Self.record("IETF.RFC.`5322`.Headers.subscript(_: Int)", expected: 0) {
                Benchmark.consume(headers[headers.startIndex])
            }
        }

        @Test
        func `A range of headers is replaced in place`() {
            var headers: IETF.RFC.`5322`.Headers = [IETF.RFC.`5322`.Header(name: .subject, value: 1)]
            let replacement: IETF.RFC.`5322`.Headers = [IETF.RFC.`5322`.Header(name: .comments, value: 2)]
            Self.record("IETF.RFC.`5322`.Headers.replaceSubrange(_:with:)", expected: 0) {
                headers.replaceSubrange(headers.startIndex..<headers.endIndex, with: replacement)
                Benchmark.consume(headers.count)
            }
        }
    }
#endif
