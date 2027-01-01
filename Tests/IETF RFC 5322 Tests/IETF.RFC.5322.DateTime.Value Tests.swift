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

    @Test(.tags(.`rule day-of-week`, .`rule day-name`))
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

    @Test(.tags(.`rule obs-zone`))
    func `a military zone letter reads as UTC in either case`() throws {
        #expect(try IETF.RFC.`5322`.DateTime("15 Nov 1994 08:12:31 z").timezoneOffsetSeconds == 0)
        #expect(try IETF.RFC.`5322`.DateTime("15 Nov 1994 08:12:31 Z").timezoneOffsetSeconds == 0)
    }

    @Test(
        .tags(.`section 3.1`, .`section 4`, .`section 3.3`, .`rule date-time`, .`section 3.6.1`, .`rule orig-date`),
        arguments: [
            (-2_208_988_800, 0, true), (-2_208_988_801, 0, false), (-2_208_988_800, -60, false), (-2_208_988_860, 60, true),
            (0, 359_940, true), (0, 360_000, false), (0, -359_940, true), (0, -360_000, false), (0, 3_661, false),
        ] as [(Int64, Int64, Bool)]
    )
    func `a message takes a date only when its reader can read it back`(seconds: Int64, offset: Int64, isGenerable: Bool) throws {
        let date = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds, timezoneOffsetSeconds: offset)
        let originator = try IETF.RFC.`5322`.Message.Originator(from: .init("a@x.test"))
        let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0)
        let resent = IETF.RFC.`5322`.Message.Resent(date: date, originator: originator)
        let trace = try IETF.RFC.`5322`.Message.Trace(received: [.init(tokens: [], date: date)])
        let error = { (name: IETF.RFC.`5322`.Header.Name) in IETF.RFC.`5322`.Message.Error.ungenerableHeader(name) }

        #expect(date.isGenerable == isGenerable)
        if isGenerable {
            let message = try IETF.RFC.`5322`.Message(originator: originator, date: date, blocks: [.resent(resent), .trace(trace)])
            let written = try IETF.RFC.`5322`.DateTime(message.date.description)
            #expect(written == date)
            #expect(written.timezoneOffsetSeconds == offset)
        } else {
            #expect(throws: error(.date)) { try IETF.RFC.`5322`.Message(originator: originator, date: date) }
            #expect(throws: error(.resentDate)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: now, blocks: [.resent(resent)])
            }
            #expect(throws: error(.received)) {
                try IETF.RFC.`5322`.Message(originator: originator, date: now, blocks: [.trace(trace)])
            }
        }
    }
}
