import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.DateTime.Components Tests` {

    typealias Components = IETF.RFC.`5322`.DateTime.Components

    static func components(
        year: Int128 = 2024,
        month: Int = 2,
        day: Int = 29,
        hour: Int = 23,
        minute: Int = 59,
        second: Int = 59,
        weekday: Int = 4
    ) throws(Components.Error) -> Components {
        try .init(year: year, month: month, day: day, hour: hour, minute: minute, second: second, weekday: weekday)
    }

    @Test
    func `components keep the largest and the smallest value of each field`() throws {
        let largest = try Self.components(month: 12, day: 31, weekday: 6)
        #expect([largest.year, largest.month, largest.day] == [2024, 12, 31])
        #expect([largest.hour, largest.minute, largest.second, largest.weekday] == [23, 59, 59, 6])
        let smallest = try Self.components(month: 1, day: 1, hour: 0, minute: 0, second: 0, weekday: 0)
        #expect([smallest.month, smallest.day, smallest.hour] == [1, 1, 0])
        #expect([smallest.minute, smallest.second, smallest.weekday] == [0, 0, 0])
    }

    @Test
    func `a field outside its range is refused with its value`() {
        #expect(throws: Components.Error.yearOutOfRange(.max)) { try Self.components(year: Int128(Int.max) + 1) }
        #expect(throws: Components.Error.yearOutOfRange(.min)) { try Self.components(year: Int128(Int.min) - 1) }
        #expect(throws: Components.Error.monthOutOfRange(0)) { try Self.components(month: 0) }
        #expect(throws: Components.Error.monthOutOfRange(13)) { try Self.components(month: 13) }
        #expect(throws: Components.Error.dayOutOfRange(0, month: 2, year: 2024)) { try Self.components(day: 0) }
        #expect(throws: Components.Error.dayOutOfRange(29, month: 2, year: 2023)) { try Self.components(year: 2023) }
        #expect(throws: Components.Error.hourOutOfRange(-1)) { try Self.components(hour: -1) }
        #expect(throws: Components.Error.hourOutOfRange(24)) { try Self.components(hour: 24) }
        #expect(throws: Components.Error.minuteOutOfRange(-1)) { try Self.components(minute: -1) }
        #expect(throws: Components.Error.minuteOutOfRange(60)) { try Self.components(minute: 60) }
        #expect(throws: Components.Error.secondOutOfRange(-1)) { try Self.components(second: -1) }
        #expect(throws: Components.Error.weekdayOutOfRange(-1)) { try Self.components(weekday: -1) }
        #expect(throws: Components.Error.weekdayOutOfRange(7)) { try Self.components(weekday: 7) }
    }

    @Test(.tags(.`rule day-of-week`, .`rule day-name`))
    func `seven days in a row have seven weekdays, from Sunday`() {
        let sunday: Int64 = 1_609_632_000
        let days = (0..<7).map { IETF.RFC.`5322`.DateTime(secondsSinceEpoch: sunday + $0 * 86_400) }
        #expect(days.map(\.components.weekday) == [0, 1, 2, 3, 4, 5, 6])
    }

    @Test
    func `the components of the earliest and the latest second are stated`() {
        let latest = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max).components
        #expect([latest.year, latest.month, latest.day] == [292_277_026_596, 12, 4])
        #expect([latest.hour, latest.minute, latest.second, latest.weekday] == [15, 30, 7, 0])
        let earliest = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .min).components
        #expect([earliest.year, earliest.month, earliest.day] == [-292_277_022_657, 1, 27])
        #expect([earliest.hour, earliest.minute, earliest.second, earliest.weekday] == [8, 29, 52, 0])
    }

    @Test
    func `an offset is added to the latest second without a limit`() {
        let latest = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max, timezoneOffsetSeconds: .max).components
        #expect(latest.year == 584_554_051_223)
        #expect([latest.month, latest.day, latest.hour, latest.minute, latest.second] == [11, 9, 7, 0, 14])
    }
}
