public import Byte
public import Calendar
public import Calendar_Gregorian
import Cursor
public import Time

#if Coder
    public import ASCII
    public import ASCII_Grammar
#else
    import ASCII
#endif

extension IETF.RFC.`5322` {

    @frozen public struct DateTime: Equatable, Hashable, Comparable {

        public let time: Calendar.Gregorian.Moment

        public let timezoneOffset: Time.Zone

        public let isLocalOffsetKnown: Bool

        public let isLeapSecond: Bool

        public init(
            time: Calendar.Gregorian.Moment,
            timezoneOffset: Time.Zone = .utc,
            localOffset: LocalOffset = .known
        ) {
            self.init(
                time: time,
                timezoneOffset: timezoneOffset,
                isLocalOffsetKnown: localOffset == .known,
                isLeapSecond: false
            )
        }

        private init(
            time: Calendar.Gregorian.Moment,
            timezoneOffset: Time.Zone,
            isLocalOffsetKnown: Bool,
            isLeapSecond: Bool
        ) {
            self.time = time
            self.timezoneOffset = timezoneOffset
            self.isLocalOffsetKnown = isLocalOffsetKnown || timezoneOffset.offset.underlying != 0
            self.isLeapSecond = isLeapSecond
        }
    }
}

extension IETF.RFC.`5322`.DateTime {

    public init(leapSecondAfter second: Self) throws(Error) {
        let next = second.secondsSinceEpoch + 1
        guard !second.isLeapSecond, next % 86_400 == 0,
            Calendar.Gregorian.Moment(secondsSinceEpoch: next).day == 1
        else {
            throw Error.misplacedLeapSecond(second.description)
        }
        self.init(
            time: Calendar.Gregorian.Moment(secondsSinceEpoch: next),
            timezoneOffset: second.timezoneOffset,
            isLocalOffsetKnown: second.isLocalOffsetKnown,
            isLeapSecond: true
        )
    }

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var input = ArraySlice(bytes)
        let value = try Self.read(&input)
        guard input.isEmpty else {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }
        self = value
    }
}

extension IETF.RFC.`5322`.DateTime: CustomStringConvertible {

    public var description: String {
        let components =
            isLeapSecond
            ? IETF.RFC.`5322`.DateTime.Components(
                local: Calendar.Gregorian.Moment(
                    secondsSinceEpoch: secondsSinceEpoch - 1 + timezoneOffsetSeconds
                )
            )
            : self.components
        let offset = abs(timezoneOffsetSeconds)
        let offsetHours = offset / Time.Conversion.Seconds.hour
        let offsetMinutes =
            (offset % Time.Conversion.Seconds.hour)
            / Time.Conversion.Seconds.minute
        let sign = isLocalOffsetKnown && timezoneOffsetSeconds >= 0 ? "+" : "-"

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
        text += Self.decimal(isLeapSecond ? 60 : components.second, width: 2)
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

    public init<Seconds: BinaryInteger>(
        secondsSinceEpoch: Seconds,
        timezoneOffsetSeconds: Seconds = 0,
        localOffset: LocalOffset = .known
    ) {
        self.init(
            time: Calendar.Gregorian.Moment(secondsSinceEpoch: Int(secondsSinceEpoch)),
            timezoneOffset: Time.Zone(seconds: Int(timezoneOffsetSeconds)),
            localOffset: localOffset
        )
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
        (lhs.time.seconds, lhs.isLeapSecond ? 0 : 1) < (rhs.time.seconds, rhs.isLeapSecond ? 0 : 1)
    }
}

extension IETF.RFC.`5322`.DateTime {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.time.seconds == rhs.time.seconds && lhs.isLeapSecond == rhs.isLeapSecond
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(time.seconds)
        hasher.combine(isLeapSecond)
    }
}

extension IETF.RFC.`5322`.DateTime {

    public var localOffset: LocalOffset {
        isLocalOffsetKnown ? .known : .unknown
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
            timezoneOffsetSeconds: timezoneOffsetSeconds,
            localOffset: localOffset
        )
    }

    public func subtractingSeconds(_ seconds: some BinaryInteger) -> Self {
        addingSeconds(-Int(seconds))
    }

    public func duration(to other: Self) -> Swift.Duration {
        .seconds(other.secondsSinceEpoch - secondsSinceEpoch)
    }

    public func withTimezone(offsetSeconds: some BinaryInteger) -> Self {
        Self(
            time: time,
            timezoneOffset: Time.Zone(seconds: Int(offsetSeconds)),
            isLocalOffsetKnown: true,
            isLeapSecond: isLeapSecond
        )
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
            .withZoneKnowledge(of: self)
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
            .withZoneKnowledge(of: self)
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
        .withZoneKnowledge(of: self)
    }

    private func withZoneKnowledge(of other: Self) -> Self {
        Self(time: time, timezoneOffset: timezoneOffset, localOffset: other.localOffset)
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
