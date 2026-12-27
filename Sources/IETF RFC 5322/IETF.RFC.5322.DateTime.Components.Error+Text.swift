extension IETF.RFC.`5322`.DateTime.Components.Error: TextOutputStreamable {

    public func write<Target: TextOutputStream>(to target: inout Target) {
        switch self {
        case .yearOutOfRange(let year):
            target.write("Year out of range: ")
            target.write(String(year))

        case .monthOutOfRange(let month):
            target.write("Month out of range: ")
            target.write(String(month))

        case .dayOutOfRange(let day, let month, let year):
            target.write("Day out of range: ")
            target.write(String(day))
            target.write(" in month ")
            target.write(String(month))
            target.write(" of year ")
            target.write(String(year))

        case .hourOutOfRange(let hour):
            target.write("Hour out of range: ")
            target.write(String(hour))

        case .minuteOutOfRange(let minute):
            target.write("Minute out of range: ")
            target.write(String(minute))

        case .secondOutOfRange(let second):
            target.write("Second out of range: ")
            target.write(String(second))

        case .weekdayOutOfRange(let weekday):
            target.write("Weekday out of range: ")
            target.write(String(weekday))
        }
    }
}
