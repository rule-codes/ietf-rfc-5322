import IETF_RFC_5322
import Testing
import Time

@Suite
struct `IETF.RFC.5322.DateTime.Value Tests` {

    @Test
    func `a moment given without a zone is in UTC`() throws {
        let date = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0)

        #expect(try IETF.RFC.`5322`.DateTime(time: date.time).timezoneOffset == .utc)
        #expect(try Set([date, date.addingSeconds(0)]).count == 1)
    }

    @Test
    func `a day starts at midnight and ends a second before the next`() throws {
        let date = try IETF.RFC.`5322`.DateTime("Tue, 15 Nov 1994 08:12:31 +0130")

        #expect(try date.startOfDay().components.hour == 0)
        #expect(try date.endOfDay().components.second == 59)
        #expect(try date.startOfDay().duration(to: date.endOfDay()) == .seconds(86_399))
    }

    @Test
    func `setting replaces the named components and keeps the rest`() throws {
        let date = try IETF.RFC.`5322`.DateTime("Tue, 15 Nov 1994 08:12:31 +0000")
        let moved = try date.setting(year: 2024, month: 2, day: 3, hour: 4, minute: 5, second: 6)
        let kept = try date.setting(day: Int?.none)

        #expect(moved.components.year == 2024)
        #expect(moved.components.month == 2)
        #expect(moved.components.day == 3)
        #expect(moved.components.hour == 4)
        #expect(moved.components.minute == 5)
        #expect(moved.components.second == 6)
        #expect(kept == date)
    }

    @Test
    func `the day name needs its comma`() {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidFormat("expected ',' after the day name")) {
            try IETF.RFC.`5322`.DateTime("Tue 15 Nov 1994 08:12:31 +0000")
        }
    }

    @Test
    func `a time without a colon is refused`() {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidTime("0812")) {
            try IETF.RFC.`5322`.DateTime("15 Nov 1994 0812 +0000")
        }
    }

    @Test
    func `a military zone letter reads as UTC in either case`() throws {
        #expect(try IETF.RFC.`5322`.DateTime("15 Nov 1994 08:12:31 z").timezoneOffsetSeconds == 0)
        #expect(try IETF.RFC.`5322`.DateTime("15 Nov 1994 08:12:31 Z").timezoneOffsetSeconds == 0)
    }
}
