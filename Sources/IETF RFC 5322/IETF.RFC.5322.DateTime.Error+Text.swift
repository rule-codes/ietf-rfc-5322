extension IETF.RFC.`5322`.DateTime.Error: TextOutputStreamable {

    public func write<Target: TextOutputStream>(to target: inout Target) {
        switch self {
        case .invalidFormat(let text):
            target.write("Invalid format: ")
            target.write(text)

        case .invalidDayName(let text):
            target.write("Invalid day name: ")
            target.write(text)

        case .invalidDay(let text):
            target.write("Invalid day: ")
            target.write(text)

        case .invalidMonth(let text):
            target.write("Invalid month: ")
            target.write(text)

        case .invalidYear(let text):
            target.write("Invalid year: ")
            target.write(text)

        case .invalidTime(let text):
            target.write("Invalid time: ")
            target.write(text)

        case .invalidHour(let text):
            target.write("Invalid hour: ")
            target.write(text)

        case .invalidMinute(let text):
            target.write("Invalid minute: ")
            target.write(text)

        case .invalidSecond(let text):
            target.write("Invalid second: ")
            target.write(text)

        case .invalidTimezone(let text):
            target.write("Invalid timezone: ")
            target.write(text)

        case .weekdayMismatch(let expected, let actual):
            target.write("Weekday mismatch: expected ")
            target.write(expected)
            target.write(", actual ")
            target.write(actual)

        case .misplacedLeapSecond(let text):
            target.write("A leap second cannot stand here: ")
            target.write(text)

        case .components(let error):
            error.write(to: &target)

        case .moment(let error):
            target.write("Date components invalid: \(error)")

        case .overflow:
            target.write("The date-time does not fit in 64-bit seconds")
        }
    }
}
