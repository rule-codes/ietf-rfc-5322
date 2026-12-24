public import Byte
public import Calendar
public import Calendar_Gregorian
import INCITS_4
public import Time

#if Coder
    public import ASCII
#else
    import ASCII
#endif

extension IETF.RFC.`5322` {

    @frozen public struct DateTime: Equatable, Hashable, Comparable {

        public let time: Calendar.Gregorian.Moment

        public let timezoneOffset: Time.Zone

        public init(time: Calendar.Gregorian.Moment, timezoneOffset: Time.Zone = .utc) {
            self.time = time
            self.timezoneOffset = timezoneOffset
        }
    }
}

extension IETF.RFC.`5322`.DateTime {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        let codes: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            var built: [ASCII.Code] = []
            built.reserveCapacity(bytes.count)
            for byte in bytes {
                built.append(try ASCII.Code(byte))
            }
            codes = built
        } catch {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        var parts: [[ASCII.Code]] = []
        var currentPart: [ASCII.Code] = []

        for code in codes {
            if code == ASCII.Code.space {
                if !currentPart.isEmpty {
                    parts.append(currentPart)
                    currentPart = []
                }
            } else {
                currentPart.append(code)
            }
        }
        if !currentPart.isEmpty {
            parts.append(currentPart)
        }

        let expectedWeekday: Int?
        if let first = parts.first, first.contains(where: { $0.isLetter }) {
            var dayNameCodes = ArraySlice(first)
            if dayNameCodes.last == ASCII.Code.comma { dayNameCodes.removeLast() }
            let dayName = String(decoding: dayNameCodes.lazy.map({ $0.underlying }), as: UTF8.self)
            guard let weekday = IETF.RFC.`5322`.DateTime.dayNames.firstIndex(of: dayName) else {
                throw Error.invalidDayName(dayName)
            }
            expectedWeekday = weekday
            parts.removeFirst()
        } else {
            expectedWeekday = nil
        }

        guard parts.count >= 5 else {
            throw Error.invalidFormat("Expected at least 5 components after the day name, got \(parts.count)")
        }

        let dayString = String(decoding: parts[0].lazy.map({ $0.underlying }), as: UTF8.self)
        guard let day = Self.decimal(dayString), day >= 1, day <= 31 else {
            throw Error.invalidDay(dayString)
        }

        let monthString = String(decoding: parts[1].lazy.map({ $0.underlying }), as: UTF8.self)
        guard let monthIndex = IETF.RFC.`5322`.DateTime.monthNames.firstIndex(of: monthString) else {
            throw Error.invalidMonth(monthString)
        }
        let month = monthIndex + 1

        let yearString = String(decoding: parts[2].lazy.map({ $0.underlying }), as: UTF8.self)
        guard let year = Self.decimal(yearString), year >= 1900 else {
            throw Error.invalidYear(yearString)
        }

        let timeCodes = parts[3]
        var timeParts: [[ASCII.Code]] = []
        var currentTimePart: [ASCII.Code] = []

        for code in timeCodes {
            if code == ASCII.Code.colon {
                if !currentTimePart.isEmpty {
                    timeParts.append(currentTimePart)
                    currentTimePart = []
                }
            } else {
                currentTimePart.append(code)
            }
        }
        if !currentTimePart.isEmpty {
            timeParts.append(currentTimePart)
        }

        guard timeParts.count >= 2, timeParts.count <= 3 else {
            let timeString = String(decoding: timeCodes.lazy.map({ $0.underlying }), as: UTF8.self)
            throw Error.invalidTime(timeString)
        }

        let hourString = String(decoding: timeParts[0].lazy.map({ $0.underlying }), as: UTF8.self)
        guard let hour = Self.decimal(hourString), hour >= 0, hour <= 23 else {
            throw Error.invalidHour(hourString)
        }

        let minuteString = String(decoding: timeParts[1].lazy.map({ $0.underlying }), as: UTF8.self)
        guard let minute = Self.decimal(minuteString), minute >= 0, minute <= 59 else {
            throw Error.invalidMinute(minuteString)
        }

        let second: Int
        if timeParts.count == 3 {
            let secondString = String(decoding: timeParts[2].lazy.map({ $0.underlying }), as: UTF8.self)
            guard let sec = Self.decimal(secondString), sec >= 0, sec <= 59 else {
                throw Error.invalidSecond(secondString)
            }
            second = sec
        } else {
            second = 0
        }

        let timezoneCodes = parts[4]
        let timezoneOffsetSeconds =
            if let obsolete = Self.obsoleteZoneOffset(String(decoding: timezoneCodes.lazy.map({ $0.underlying }), as: UTF8.self)) {
                obsolete
            } else {
                try Self.zoneOffset(timezoneCodes)
            }

        let localDateTime: IETF.RFC.`5322`.DateTime
        do throws(Calendar.Gregorian.Moment.Error) {
            localDateTime = try IETF.RFC.`5322`.DateTime(
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                second: second,
                timezoneOffsetSeconds: timezoneOffsetSeconds
            )
        } catch {
            throw Error.invalidFormat("Date components invalid: \(error)")
        }

        let actualWeekday = localDateTime.components.weekday
        if let expectedWeekday, actualWeekday != expectedWeekday {
            throw Error.weekdayMismatch(
                expected: IETF.RFC.`5322`.DateTime.dayNames[expectedWeekday],
                actual: IETF.RFC.`5322`.DateTime.dayNames[actualWeekday]
            )
        }

        self = localDateTime
    }
}

extension IETF.RFC.`5322`.DateTime: CustomStringConvertible {

    public var description: String {
        let components = self.components
        let offset = abs(timezoneOffsetSeconds)
        let offsetHours = offset / Time.Conversion.Seconds.hour
        let offsetMinutes =
            (offset % Time.Conversion.Seconds.hour)
            / Time.Conversion.Seconds.minute
        let sign = timezoneOffsetSeconds >= 0 ? "+" : "-"

        var text = Self.dayNames[components.weekday]
        text += ", "
        text += Self.decimal(components.day, width: 2)
        text += " "
        text += Self.monthNames[components.month - 1]
        text += " "
        text += Self.decimal(components.year, width: 4)
        text += " "
        text += Self.decimal(components.hour, width: 2)
        text += ":"
        text += Self.decimal(components.minute, width: 2)
        text += ":"
        text += Self.decimal(components.second, width: 2)
        text += " "
        text += sign
        text += Self.decimal(offsetHours, width: 2)
        text += Self.decimal(offsetMinutes, width: 2)
        return text
    }

    private static func decimal(_ value: Int, width: Int) -> String {
        let digits = String(value)
        guard digits.count < width else { return digits }
        return String(repeating: "0", count: width - digits.count) + digits
    }
}

extension IETF.RFC.`5322`.DateTime {

    public init<Seconds: BinaryInteger>(secondsSinceEpoch: Seconds, timezoneOffsetSeconds: Seconds = 0) {
        self.time = Calendar.Gregorian.Moment(secondsSinceEpoch: Int(secondsSinceEpoch))
        self.timezoneOffset = Time.Zone(seconds: Int(timezoneOffsetSeconds))
    }
}

extension IETF.RFC.`5322`.DateTime {

    public init<Number: BinaryInteger>(
        year: Number,
        month: Number,
        day: Number,
        hour: Number = 0,
        minute: Number = 0,
        second: Number = 0,
        timezoneOffsetSeconds: Number = 0
    ) throws(Calendar.Gregorian.Moment.Error) {

        let local = try Calendar.Gregorian.Moment(
            year: Int(year),
            month: Int(clamping: month),
            day: Int(clamping: day),
            hour: Int(clamping: hour),
            minute: Int(clamping: minute),
            second: Int(clamping: second)
        )

        let offset = Int(timezoneOffsetSeconds)
        self.init(
            secondsSinceEpoch: Int(local.seconds - Int128(offset)),
            timezoneOffsetSeconds: offset
        )
    }
}

extension IETF.RFC.`5322`.DateTime {

    public var secondsSinceEpoch: Int {
        Int(time.seconds)
    }

    public var timezoneOffsetSeconds: Int {
        guard let seconds = Int(exactly: timezoneOffset.offset.underlying) else {
            preconditionFailure()
        }
        return seconds
    }
}

extension IETF.RFC.`5322`.DateTime {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.time.seconds < rhs.time.seconds
    }
}

extension IETF.RFC.`5322`.DateTime {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.time.seconds == rhs.time.seconds
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(time.seconds)
    }
}

extension IETF.RFC.`5322`.DateTime {

    public var components: IETF.RFC.`5322`.DateTime.Components {
        IETF.RFC.`5322`.DateTime.Components(
            local: Calendar.Gregorian.Moment(secondsSinceEpoch: secondsSinceEpoch + timezoneOffsetSeconds)
        )
    }
}

extension IETF.RFC.`5322`.DateTime {

    public static let monthNames = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ]

    public static let dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
}

extension IETF.RFC.`5322`.DateTime {

    public func addingSeconds(_ seconds: some BinaryInteger) -> Self {
        Self(
            secondsSinceEpoch: secondsSinceEpoch + Int(seconds),
            timezoneOffsetSeconds: timezoneOffsetSeconds
        )
    }

    public func subtractingSeconds(_ seconds: some BinaryInteger) -> Self {
        addingSeconds(-Int(seconds))
    }

    public func duration(to other: Self) -> Swift.Duration {
        .seconds(other.secondsSinceEpoch - secondsSinceEpoch)
    }

    public func withTimezone(offsetSeconds: some BinaryInteger) -> Self {
        Self(secondsSinceEpoch: secondsSinceEpoch, timezoneOffsetSeconds: Int(offsetSeconds))
    }

    public func startOfDay() -> Self {
        let components = self.components

        do throws(Calendar.Gregorian.Moment.Error) {
            return try Self(
                year: components.year,
                month: components.month,
                day: components.day,
                hour: 0,
                minute: 0,
                second: 0,
                timezoneOffsetSeconds: timezoneOffsetSeconds
            )
        } catch {
            preconditionFailure()
        }
    }

    public func endOfDay() -> Self {
        let components = self.components

        do throws(Calendar.Gregorian.Moment.Error) {
            return try Self(
                year: components.year,
                month: components.month,
                day: components.day,
                hour: 23,
                minute: 59,
                second: 59,
                timezoneOffsetSeconds: timezoneOffsetSeconds
            )
        } catch {
            preconditionFailure()
        }
    }

    public func setting<Number: BinaryInteger>(
        year: Number? = nil,
        month: Number? = nil,
        day: Number? = nil,
        hour: Number? = nil,
        minute: Number? = nil,
        second: Number? = nil
    ) throws(Calendar.Gregorian.Moment.Error) -> Self {
        let current = components
        return try Self(
            year: year.map { Int($0) } ?? current.year,
            month: month.map { Int(clamping: $0) } ?? current.month,
            day: day.map { Int(clamping: $0) } ?? current.day,
            hour: hour.map { Int(clamping: $0) } ?? current.hour,
            minute: minute.map { Int(clamping: $0) } ?? current.minute,
            second: second.map { Int(clamping: $0) } ?? current.second,
            timezoneOffsetSeconds: timezoneOffsetSeconds
        )
    }
}

extension IETF.RFC.`5322`.DateTime {

    private static func decimal(_ text: String) -> Int? {
        guard !text.isEmpty, text.utf8.allSatisfy({ $0 >= 0x30 && $0 <= 0x39 }) else { return nil }
        return Int(text)
    }
}

extension IETF.RFC.`5322`.DateTime {

    static func zoneOffset(_ timezoneCodes: [ASCII.Code]) throws(Error) -> Int {
        guard timezoneCodes.count == 5 else {
            let timezoneString = String(decoding: timezoneCodes.lazy.map({ $0.underlying }), as: UTF8.self)
            throw Error.invalidTimezone(timezoneString)
        }

        guard timezoneCodes[0] == ASCII.Code.plus || timezoneCodes[0] == ASCII.Code.hyphen else {
            let timezoneString = String(decoding: timezoneCodes.lazy.map({ $0.underlying }), as: UTF8.self)
            throw Error.invalidTimezone(timezoneString)
        }
        let sign = timezoneCodes[0] == ASCII.Code.plus ? 1 : -1
        let offsetCodes = timezoneCodes.dropFirst()

        let offsetHoursCodes = offsetCodes.prefix(2)
        let offsetMinutesCodes = offsetCodes.suffix(2)

        let offsetHoursString = String(decoding: offsetHoursCodes.lazy.map({ $0.underlying }), as: UTF8.self)
        let offsetMinutesString = String(decoding: offsetMinutesCodes.lazy.map({ $0.underlying }), as: UTF8.self)

        guard let offsetHours = Self.decimal(offsetHoursString),
            let offsetMinutes = Self.decimal(offsetMinutesString),
            offsetHours >= 0, offsetHours <= 23,
            offsetMinutes >= 0, offsetMinutes <= 59
        else {
            let timezoneString = String(decoding: timezoneCodes.lazy.map({ $0.underlying }), as: UTF8.self)
            throw Error.invalidTimezone(timezoneString)
        }

        return
            sign
            * (offsetHours * Time.Conversion.Seconds.hour + offsetMinutes
                * Time.Conversion.Seconds.minute)

    }

    static func obsoleteZoneOffset(_ name: String) -> Int? {
        let hour = Time.Conversion.Seconds.hour
        switch String(decoding: name.utf8.map { (97...122).contains($0) ? $0 - 32 : $0 }, as: UTF8.self) {
        case "UT", "GMT": return 0
        case "EST": return -5 * hour
        case "EDT": return -4 * hour
        case "CST": return -6 * hour
        case "CDT": return -5 * hour
        case "MST": return -7 * hour
        case "MDT": return -6 * hour
        case "PST": return -8 * hour
        case "PDT": return -7 * hour

        default:
            guard name.utf8.count == 1, let letter = name.utf8.first, (65...90).contains(letter) || (97...122).contains(letter),
                letter != 74, letter != 106
            else { return nil }
            return 0
        }
    }
}

#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.DateTime: ASCII.Parseable {}

    extension IETF.RFC.`5322`.DateTime: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            IETF.RFC.`5322`.Scan.append(value.description, into: &buffer)
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`5322`.Scan.append(value.description, into: &buffer)
        }
    }
#endif
