extension IETF.RFC.`5322`.DateTime {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {
        case invalidFormat(String)
        case invalidDayName(String)
        case invalidDay(String)
        case invalidMonth(String)
        case invalidYear(String)
        case invalidTime(String)
        case invalidHour(String)
        case invalidMinute(String)
        case invalidSecond(String)
        case invalidTimezone(String)
        case weekdayMismatch(expected: String, actual: String)

        case components(IETF.RFC.`5322`.DateTime.Components.Error)
    }
}
