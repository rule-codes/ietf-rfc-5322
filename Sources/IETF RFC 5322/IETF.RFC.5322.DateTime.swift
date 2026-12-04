import ASCII
public import Byte
public import Calendar
public import Calendar_Gregorian
import INCITS_4_1986
public import Time

extension IETF.RFC.`5322` {

    public struct DateTime: Sendable, Equatable, Hashable, Comparable {

        public let time: Calendar.Gregorian.DateTime

        public let timezoneOffset: Time.Zone

        public init(time: Calendar.Gregorian.DateTime, timezoneOffset: Time.Zone = .utc) {
            self.time = time
            self.timezoneOffset = timezoneOffset
        }
    }
}

extension IETF.RFC.`5322` {
    @available(*, deprecated, renamed: "DateTime")
    public typealias Date = IETF.RFC.`5322`.DateTime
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
            let dayNameCodes = first.last == ASCII.Code.comma ? first.dropLast() : first[...]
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

        let timezoneOffsetSeconds =
            sign
            * (offsetHours * Calendar.Gregorian.TimeConstants.secondsPerHour + offsetMinutes
                * Calendar.Gregorian.TimeConstants.secondsPerMinute)

        let localDateTime: IETF.RFC.`5322`.DateTime
        do throws(Calendar.Gregorian.DateTime.Error) {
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
        let offsetHours = offset / Calendar.Gregorian.TimeConstants.secondsPerHour
        let offsetMinutes =
            (offset % Calendar.Gregorian.TimeConstants.secondsPerHour)
            / Calendar.Gregorian.TimeConstants.secondsPerMinute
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
        self.time = Calendar.Gregorian.DateTime(secondsSinceEpoch: Int(secondsSinceEpoch))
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
    ) throws(Calendar.Gregorian.DateTime.Error) {

        let local = try Calendar.Gregorian.DateTime(
            year: Int(year),
            month: Int(clamping: month),
            day: Int(clamping: day),
            hour: Int(clamping: hour),
            minute: Int(clamping: minute),
            second: Int(clamping: second)
        )

        let offset = Int(timezoneOffsetSeconds)
        self.init(
            secondsSinceEpoch: Int(local.secondsSinceEpoch - Int128(offset)),
            timezoneOffsetSeconds: offset
        )
    }
}

extension IETF.RFC.`5322`.DateTime {

    public var secondsSinceEpoch: Int {
        Int(time.secondsSinceEpoch)
    }

    public var timezoneOffsetSeconds: Int {
        guard let seconds = Int(exactly: timezoneOffset.offset.underlying) else {
            preconditionFailure("The zone offset \(timezoneOffset) is outside Int seconds")
        }
        return seconds
    }
}

extension IETF.RFC.`5322`.DateTime {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.time.secondsSinceEpoch < rhs.time.secondsSinceEpoch
    }
}

extension IETF.RFC.`5322`.DateTime {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.time.secondsSinceEpoch == rhs.time.secondsSinceEpoch
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(time.secondsSinceEpoch)
    }
}

extension IETF.RFC.`5322`.DateTime {

    public var components: IETF.RFC.`5322`.DateTime.Components {
        IETF.RFC.`5322`.DateTime.Components(
            local: Calendar.Gregorian.DateTime(secondsSinceEpoch: secondsSinceEpoch + timezoneOffsetSeconds)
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

    /// The time from this date-time to `other`, negative when `other` is earlier
    public func duration(to other: Self) -> Swift.Duration {
        .seconds(other.secondsSinceEpoch - secondsSinceEpoch)
    }

    @available(*, deprecated, message: "rewrite: duration(to: $0).components.seconds")
    public func distance(to other: Self) -> Int {
        other.secondsSinceEpoch - secondsSinceEpoch
    }

    public func withTimezone(offsetSeconds: some BinaryInteger) -> Self {
        Self(secondsSinceEpoch: secondsSinceEpoch, timezoneOffsetSeconds: Int(offsetSeconds))
    }

    public func startOfDay() -> Self {
        let components = self.components

        do throws(Calendar.Gregorian.DateTime.Error) {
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
            preconditionFailure("Components of a valid date at a fixed time of day are always valid: \(error)")
        }
    }

    public func endOfDay() -> Self {
        let components = self.components

        do throws(Calendar.Gregorian.DateTime.Error) {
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
            preconditionFailure("Components of a valid date at a fixed time of day are always valid: \(error)")
        }
    }

    public func setting<Number: BinaryInteger>(
        year: Number? = nil,
        month: Number? = nil,
        day: Number? = nil,
        hour: Number? = nil,
        minute: Number? = nil,
        second: Number? = nil
    ) throws(Calendar.Gregorian.DateTime.Error) -> Self {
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
