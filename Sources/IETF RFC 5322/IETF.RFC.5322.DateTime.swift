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

        public let secondsSinceEpoch: Int64

        public let timezoneOffsetSeconds: Int64

        public let isLocalOffsetKnown: Bool

        public let isLeapSecond: Bool

        public init(
            secondsSinceEpoch: Int64,
            timezoneOffsetSeconds: Int64 = 0,
            localOffset: LocalOffset = .known
        ) {
            self.init(
                secondsSinceEpoch: secondsSinceEpoch,
                timezoneOffsetSeconds: timezoneOffsetSeconds,
                isLocalOffsetKnown: localOffset == .known,
                isLeapSecond: false
            )
        }

        private init(
            secondsSinceEpoch: Int64,
            timezoneOffsetSeconds: Int64,
            isLocalOffsetKnown: Bool,
            isLeapSecond: Bool
        ) {
            self.secondsSinceEpoch = secondsSinceEpoch
            self.timezoneOffsetSeconds = timezoneOffsetSeconds
            self.isLocalOffsetKnown = isLocalOffsetKnown || timezoneOffsetSeconds != 0
            self.isLeapSecond = isLeapSecond
        }
    }
}

extension IETF.RFC.`5322`.DateTime {

    public init(
        time: Calendar.Gregorian.Moment,
        timezoneOffset: Time.Zone = .utc,
        localOffset: LocalOffset = .known
    ) throws(Error) {
        guard
            let seconds = Int64(exactly: time.seconds),
            let offset = Int(exactly: timezoneOffset.offset.underlying)
        else { throw .overflow }
        self.init(secondsSinceEpoch: seconds, timezoneOffsetSeconds: Int64(offset), localOffset: localOffset)
    }

    init(
        local: Calendar.Gregorian.Moment,
        timezoneOffsetSeconds offset: Int64,
        localOffset: LocalOffset
    ) throws(Error) {
        guard let localSeconds = Int64(exactly: local.seconds) else { throw .overflow }
        let (seconds, isOverflowing) = localSeconds.subtractingReportingOverflow(offset)
        guard !isOverflowing else { throw .overflow }
        self.init(secondsSinceEpoch: seconds, timezoneOffsetSeconds: offset, localOffset: localOffset)
    }

    public var time: Calendar.Gregorian.Moment {
        Calendar.Gregorian.Moment(secondsSinceEpoch: secondsSinceEpoch)
    }

    public var timezoneOffset: Time.Zone {
        Time.Zone(seconds: Difference(exactly: Int(timezoneOffsetSeconds)))
    }
}

extension IETF.RFC.`5322`.DateTime {

    public init(leapSecondAfter second: Self) throws(Error) {
        let next = second.secondsSinceEpoch &+ 1
        guard !second.isLeapSecond, next % 86_400 == 0, Components(secondsSinceEpoch: next).day == 1 else {
            throw Error.misplacedLeapSecond(second.description)
        }
        self.init(
            secondsSinceEpoch: next,
            timezoneOffsetSeconds: second.timezoneOffsetSeconds,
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
        let components = Components(
            secondsSinceEpoch: secondsSinceEpoch,
            timezoneOffsetSeconds: timezoneOffsetSeconds,
            isLeapSecond: isLeapSecond
        )
        let offsetMinutes = timezoneOffsetSeconds.magnitude / 60

        var text = components.dayName
        text += ", "
        text += Self.decimal(components.day, width: 2)
        text += " "
        text += components.monthName
        text += " "

        var clock = Self.decimal(components.year, width: 4)
        clock += " "
        clock += Self.decimal(components.hour, width: 2)
        clock += ":"
        clock += Self.decimal(components.minute, width: 2)
        clock += ":"
        clock += Self.decimal(isLeapSecond ? 60 : components.second, width: 2)

        var zone = isLocalOffsetKnown && timezoneOffsetSeconds >= 0 ? " +" : " -"
        zone += Self.decimal(offsetMinutes / 60, width: 2)
        zone += Self.decimal(offsetMinutes % 60, width: 2)

        text += clock
        text += zone
        return text
    }

    private static func decimal(_ value: some BinaryInteger, width: Int) -> String {
        var digits = String(value)
        while digits.utf8.count < width { digits = "0" + digits }
        return digits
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
    ) throws(Error) {
        guard let year = Int(exactly: year), let offset = Int64(exactly: timezoneOffsetSeconds) else {
            throw .overflow
        }
        let local: Calendar.Gregorian.Moment
        do throws(Calendar.Gregorian.Moment.Error) {
            local = try Calendar.Gregorian.Moment(
                year: year,
                month: Int(clamping: month),
                day: Int(clamping: day),
                hour: Int(clamping: hour),
                minute: Int(clamping: minute),
                second: Int(clamping: second)
            )
        } catch {
            throw .moment(error)
        }
        try self.init(local: local, timezoneOffsetSeconds: offset, localOffset: .known)
    }
}

extension IETF.RFC.`5322`.DateTime {

    public var isGenerable: Bool {
        guard timezoneOffsetSeconds % 60 == 0, timezoneOffsetSeconds.magnitude < 360_000 else { return false }
        let written = Components(
            secondsSinceEpoch: secondsSinceEpoch,
            timezoneOffsetSeconds: timezoneOffsetSeconds,
            isLeapSecond: isLeapSecond
        )
        return written.year >= 1900
    }
}

extension IETF.RFC.`5322`.DateTime {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.secondsSinceEpoch, lhs.isLeapSecond ? 0 : 1) < (rhs.secondsSinceEpoch, rhs.isLeapSecond ? 0 : 1)
    }
}

extension IETF.RFC.`5322`.DateTime {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.secondsSinceEpoch == rhs.secondsSinceEpoch && lhs.isLeapSecond == rhs.isLeapSecond
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(secondsSinceEpoch)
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
        Components(secondsSinceEpoch: secondsSinceEpoch, timezoneOffsetSeconds: timezoneOffsetSeconds)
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

    public func addingSeconds(_ seconds: some BinaryInteger) throws(Error) -> Self {
        guard let seconds = Int64(exactly: seconds) else { throw .overflow }
        return try shifted(secondsSinceEpoch.addingReportingOverflow(seconds))
    }

    public func subtractingSeconds(_ seconds: some BinaryInteger) throws(Error) -> Self {
        guard let seconds = Int64(exactly: seconds) else { throw .overflow }
        return try shifted(secondsSinceEpoch.subtractingReportingOverflow(seconds))
    }

    private func shifted(_ seconds: (partialValue: Int64, overflow: Bool)) throws(Error) -> Self {
        guard !seconds.overflow else { throw .overflow }
        return Self(
            secondsSinceEpoch: seconds.partialValue,
            timezoneOffsetSeconds: timezoneOffsetSeconds,
            localOffset: localOffset
        )
    }

    public func duration(to other: Self) -> Swift.Duration {
        .seconds(Int128(other.secondsSinceEpoch) - Int128(secondsSinceEpoch))
    }

    public func withTimezone(offsetSeconds: Int64) -> Self {
        Self(
            secondsSinceEpoch: secondsSinceEpoch,
            timezoneOffsetSeconds: offsetSeconds,
            isLocalOffsetKnown: true,
            isLeapSecond: isLeapSecond
        )
    }

    public func startOfDay() throws(Error) -> Self {
        try setting(hour: 0, minute: 0, second: 0)
    }

    public func endOfDay() throws(Error) -> Self {
        try setting(hour: 23, minute: 59, second: 59)
    }

    public func setting<Number: BinaryInteger>(
        year: Number? = nil,
        month: Number? = nil,
        day: Number? = nil,
        hour: Number? = nil,
        minute: Number? = nil,
        second: Number? = nil
    ) throws(Error) -> Self {
        let current = components
        let moved = try Self(
            year: year.map { Int128(clamping: $0) } ?? Int128(current.year),
            month: month.map { Int128(clamping: $0) } ?? Int128(current.month),
            day: day.map { Int128(clamping: $0) } ?? Int128(current.day),
            hour: hour.map { Int128(clamping: $0) } ?? Int128(current.hour),
            minute: minute.map { Int128(clamping: $0) } ?? Int128(current.minute),
            second: second.map { Int128(clamping: $0) } ?? Int128(current.second),
            timezoneOffsetSeconds: Int128(timezoneOffsetSeconds)
        )
        return Self(
            secondsSinceEpoch: moved.secondsSinceEpoch,
            timezoneOffsetSeconds: timezoneOffsetSeconds,
            localOffset: localOffset
        )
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
