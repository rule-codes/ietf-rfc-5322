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
            Self.record("IETF.RFC.`5322`.Header.Name.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header.Name(ascii: name)) } catch {}
            }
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
            Self.record("IETF.RFC.`5322`.Header.serialize(_: IETF.RFC.`5322`.Header, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 0) {
                bytes.removeAll(keepingCapacity: true)
                IETF.RFC.`5322`.Header.serialize(header, into: &bytes)
                Benchmark.consume(bytes.count)
            }
            Self.record("IETF.RFC.`5322`.Header.serialize(_: IETF.RFC.`5322`.Header, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 0) {
                codes.removeAll(keepingCapacity: true)
                IETF.RFC.`5322`.Header.serialize(header, into: &codes)
                Benchmark.consume(codes.count)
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
            Self.record("IETF.RFC.`5322`.Header.init(ascii:)", expected: 2) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header(ascii: subject)) } catch {}
            }
            Self.record("IETF.RFC.`5322`.Headers.init(dictionaryLiteral:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`5322`.Headers(dictionaryLiteral: (header.name, header.value)))
            }
            Self.record("IETF.RFC.`5322`.DateTime.init(ascii:)", expected: 619) {
                do { Benchmark.consume(try IETF.RFC.`5322`.DateTime(ascii: date)) } catch {}
            }
            Self.record("IETF.RFC.`5322`.DateTime.init(secondsSinceEpoch:timezoneOffsetSeconds:localOffset:)", expected: 154) {
                Benchmark.consume(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 880_127_706, timezoneOffsetSeconds: -21_600))
            }
            Self.record("IETF.RFC.`5322`.DateTime.init(year:month:day:hour:minute:second:timezoneOffsetSeconds:)", expected: 256) {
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
            Self.record("IETF.RFC.`5322`.Mailbox.init(ascii:)", expected: 53) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox(ascii: address)) } catch {}
            }
            Self.record("IETF.RFC.`5322`.Mailbox.init(rawValue:)", expected: 54) {
                Benchmark.consume(IETF.RFC.`5322`.Mailbox(rawValue: text))
            }
            Self.record("IETF.RFC.`5322`.Mailbox.LocalPart.init(ascii:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Mailbox.LocalPart(ascii: local)) } catch {}
            }
            Self.record("IETF.RFC.`5322`.Message.ID.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message.ID(ascii: identifier)) } catch {}
            }
        }
    }
#endif
