import Calendar
import Calendar_Gregorian

extension IETF.RFC.`5322`.DateTime {

    public struct Components: Sendable, Equatable {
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
            let year = Int(year)
            let month = Int(clamping: month)
            let day = Int(clamping: day)
            let hour = Int(clamping: hour)
            let minute = Int(clamping: minute)
            let second = Int(clamping: second)
            let weekday = Int(clamping: weekday)

            guard (1...12).contains(month) else {
                throw Error.monthOutOfRange(month)
            }

            let maxDay = Calendar.Gregorian.days(in: Calendar.Gregorian.Year(year))[month - 1]
            guard (1...maxDay).contains(day) else {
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

    /// The components of a local date-time, with the week day counted from 0 for Sunday
    init(local: Calendar.Gregorian.Moment) {
        self.year = Int(local.year)
        self.month = Int(local.month)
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
