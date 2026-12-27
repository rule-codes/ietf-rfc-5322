import Calendar
import Calendar_Gregorian

extension IETF.RFC.`5322`.DateTime {

    @frozen public struct Components: Equatable {
        public let year: Int
        public let month: Int
        public let day: Int
        public let hour: Int
        public let minute: Int
        public let second: Int
        public let weekday: Int

        public init(
            year: some BinaryInteger,
            month: some BinaryInteger,
            day: some BinaryInteger,
            hour: some BinaryInteger,
            minute: some BinaryInteger,
            second: some BinaryInteger,
            weekday: some BinaryInteger
        ) throws(Error) {
            guard let exactYear = Int(exactly: year) else {
                throw Error.yearOutOfRange(Int(clamping: year))
            }
            let year = exactYear
            let month = Int(clamping: month)
            let day = Int(clamping: day)
            let hour = Int(clamping: hour)
            let minute = Int(clamping: minute)
            let second = Int(clamping: second)
            let weekday = Int(clamping: weekday)

            guard (1...12).contains(month) else {
                throw Error.monthOutOfRange(month)
            }

            do throws(Calendar.Gregorian.Moment.Error) {
                _ = try Calendar.Gregorian.Moment(year: year, month: month, day: day, hour: 0, minute: 0, second: 0)
            } catch {
                throw Error.dayOutOfRange(day, month: month, year: year)
            }

            guard (0...23).contains(hour) else {
                throw Error.hourOutOfRange(hour)
            }

            guard (0...59).contains(minute) else {
                throw Error.minuteOutOfRange(minute)
            }

            guard (0...59).contains(second) else {
                throw Error.secondOutOfRange(second)
            }

            guard (0...6).contains(weekday) else {
                throw Error.weekdayOutOfRange(weekday)
            }

            self.year = year
            self.month = month
            self.day = day
            self.hour = hour
            self.minute = minute
            self.second = second
            self.weekday = weekday
        }
    }
}

extension IETF.RFC.`5322`.DateTime.Components {

    init(secondsSinceEpoch seconds: Int64, timezoneOffsetSeconds offset: Int64 = 0, isLeapSecond: Bool = false) {
        let cycle: Int64 = 146_097 * 86_400
        let cycles = seconds / cycle + offset / cycle
        self.init(
            local: Calendar.Gregorian.Moment(secondsSinceEpoch: seconds % cycle + offset % cycle - (isLeapSecond ? 1 : 0)),
            yearsLater: Int(cycles * 400)
        )
    }

    init(local: Calendar.Gregorian.Moment, yearsLater years: Int = 0) {
        self.year = Int(local.year) &+ years
        self.month = Swift::min(Swift::max(Int(local.month), 1), 12)
        self.day = local.day.rawValue
        self.hour = local.hour.value
        self.minute = local.minute.value
        self.second = local.second.value
        switch local.weekday {
        case .sunday: self.weekday = 0
        case .monday: self.weekday = 1
        case .tuesday: self.weekday = 2
        case .wednesday: self.weekday = 3
        case .thursday: self.weekday = 4
        case .friday: self.weekday = 5
        case .saturday: self.weekday = 6
        }
    }
}

extension IETF.RFC.`5322`.DateTime.Components {

    var dayName: String { IETF.RFC.`5322`.DateTime.dayNames[weekday] }

    var monthName: String { IETF.RFC.`5322`.DateTime.monthNames[month - 1] }
}

extension IETF.RFC.`5322`.DateTime.Components: Swift.Hashable {}
