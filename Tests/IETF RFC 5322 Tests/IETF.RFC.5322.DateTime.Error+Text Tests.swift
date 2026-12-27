import Calendar_Gregorian
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.DateTime.Error+Text Tests` {

    static let texts: [(IETF.RFC.`5322`.DateTime.Error, String)] = [
        (.invalidFormat("x"), "Invalid format: x"),
        (.invalidDayName("x"), "Invalid day name: x"),
        (.invalidDay("x"), "Invalid day: x"),
        (.invalidMonth("x"), "Invalid month: x"),
        (.invalidYear("x"), "Invalid year: x"),
        (.invalidTime("x"), "Invalid time: x"),
        (.invalidHour("x"), "Invalid hour: x"),
        (.invalidMinute("x"), "Invalid minute: x"),
        (.invalidSecond("x"), "Invalid second: x"),
        (.invalidTimezone("x"), "Invalid timezone: x"),
        (.weekdayMismatch(expected: "Mon", actual: "Tue"), "Weekday mismatch: expected Mon, actual Tue"),
        (.misplacedLeapSecond("x"), "A leap second cannot stand here: x"),
        (.components(.yearOutOfRange(-1)), "Year out of range: -1"),
        (.components(.monthOutOfRange(13)), "Month out of range: 13"),
        (.components(.dayOutOfRange(30, month: 2, year: 2024)), "Day out of range: 30 in month 2 of year 2024"),
        (.components(.hourOutOfRange(24)), "Hour out of range: 24"),
        (.components(.minuteOutOfRange(60)), "Minute out of range: 60"),
        (.components(.secondOutOfRange(61)), "Second out of range: 61"),
        (.components(.weekdayOutOfRange(7)), "Weekday out of range: 7"),
        (.moment(.monthOutOfRange(13)), "Date components invalid: monthOutOfRange(13)"),
        (.overflow, "The date-time does not fit in 64-bit seconds"),
    ]

    @Test(arguments: texts)
    func `an error states its fault`(_ error: IETF.RFC.`5322`.DateTime.Error, _ text: String) {
        var written = ""
        error.write(to: &written)
        #expect(written == text)
        #expect(IETF.RFC.`5322`.Error.dateTime(error).description == "DateTime error: " + text)
    }
}
