#if Coder
    import ASCII
    import Calendar
    import Calendar_Gregorian
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.DateTime {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Coder {

        public typealias Output = IETF.RFC.`5322`.DateTime

        public typealias Failure = IETF.RFC.`5322`.DateTime.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let parts: IETF.RFC.`5322`.DateTime.Fields.Output
            do throws(IETF.RFC.`5322`.DateTime.Fields.Error) {
                parts = try IETF.RFC.`5322`.DateTime.Fields.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .invalidFormat("\(error)")
            }

            let monthName = String(decoding: parts.month, as: UTF8.self)
            guard let monthIndex = IETF.RFC.`5322`.DateTime.monthNames.firstIndex(of: monthName) else {
                input.seek(to: start)
                throw .invalidMonth(monthName)
            }

            let zone = String(decoding: parts.zone, as: UTF8.self)
            let offset: Int
            if let obsolete = IETF.RFC.`5322`.DateTime.obsoleteZoneOffset(zone) {
                offset = obsolete
            } else {
                guard parts.zone.count == 5,
                    let sign = Self.sign(parts.zone[0]),
                    let hours = Self.decimal(parts.zone[1...2]), hours <= 23,
                    let minutes = Self.decimal(parts.zone[3...4]), minutes <= 59
                else {
                    input.seek(to: start)
                    throw .invalidTimezone(zone)
                }
                offset = sign * (hours * 3600 + minutes * 60)
            }

            let dateTime: IETF.RFC.`5322`.DateTime
            do throws(Calendar.Gregorian.Moment.Error) {
                dateTime = try IETF.RFC.`5322`.DateTime(
                    year: parts.year,
                    month: monthIndex + 1,
                    day: parts.day,
                    hour: parts.hour,
                    minute: parts.minute,
                    second: parts.second ?? 0,
                    timezoneOffsetSeconds: offset
                )
            } catch {
                input.seek(to: start)
                throw .invalidFormat("Date components invalid: \(error)")
            }

            if let dayOfWeek = parts.dayOfWeek {
                let dayName = String(decoding: dayOfWeek, as: UTF8.self)
                guard let expected = IETF.RFC.`5322`.DateTime.dayNames.firstIndex(of: dayName) else {
                    input.seek(to: start)
                    throw .invalidDayName(dayName)
                }
                let actual = dateTime.components.weekday
                guard actual == expected else {
                    input.seek(to: start)
                    throw .weekdayMismatch(
                        expected: IETF.RFC.`5322`.DateTime.dayNames[expected],
                        actual: IETF.RFC.`5322`.DateTime.dayNames[actual]
                    )
                }
            }

            return dateTime
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`5322`.DateTime.serialize(output, into: &buffer)
        }

        private static func decimal(_ bytes: some Swift::Collection<Byte>) -> Int? {
            bytes.reduce(Int?.some(0)) { value, byte in
                guard let value, (0x30...0x39).contains(byte.bitPattern) else { return nil }
                return value * 10 + Int(byte.bitPattern - 0x30)
            }
        }

        private static func sign(_ byte: Byte) -> Int? {
            switch byte.bitPattern {
            case 0x2B: 1
            case 0x2D: -1
            default: nil
            }
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }
#endif
