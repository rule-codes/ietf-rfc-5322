import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.DateTime+read Tests` {

    private static let folded =
        "Thu,\r\n      13\r\n        Feb\r\n          1969\r\n      23:32\r\n               -0330 (Newfoundland Time)"

    private static func seconds(_ text: String) throws -> Int64 {
        try IETF.RFC.`5322`.DateTime(text).secondsSinceEpoch
    }

    @Test
    func `the folded date of Appendix A.5 reads`() throws {
        let date = try IETF.RFC.`5322`.DateTime(Self.folded)
        #expect(date.secondsSinceEpoch == -27_723_480)
        #expect(date.timezoneOffsetSeconds == -12_600)
    }

    @Test(arguments: ["Fri,21 Nov 1997 09:55:06 -0600", "Fri,\t21\tNov\t1997\t09:55:06\t-0600"])
    func `white space may be a tab or absent after the comma`(text: String) throws {
        #expect(try Self.seconds(text) == 880_127_706)
    }

    @Test(arguments: [" junk", " +0000", " x", " (open", ",", "\r\nNext"])
    func `whatever follows the zone and its CFWS is refused`(rest: String) {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.self) {
            try IETF.RFC.`5322`.DateTime("Fri, 21 Nov 1997 09:55:06 -0600" + rest)
        }
    }

    @Test(.tags(.`section 4.3`, .`rule obs-day-of-week`, .`rule obs-day`, .`rule obs-hour`, .`rule obs-minute`, .`rule obs-second`))
    func `the obsolete date of Appendix A.6.2 reads`() throws {
        let date = try IETF.RFC.`5322`.DateTime("21 Nov 97 09:55:06 GMT")
        #expect(date.components.year == 1997)
        #expect(date.secondsSinceEpoch == 880_106_106)
    }

    @Test(.tags(.`rule obs-year`), arguments: [("00", 2000), ("49", 2049), ("50", 1950), ("99", 1999), ("103", 2003), ("1900", 1900)])
    func `an obsolete year counts from 2000 or 1900`(written: String, year: Int) throws {
        #expect(try IETF.RFC.`5322`.DateTime("1 Jul \(written) 10:52:37 +0200").components.year == year)
    }

    @Test(.tags(.`rule year`), arguments: ["7", "1899", "1800", "0097"])
    func `a year before 1900 or of one digit is refused`(year: String) {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidYear(year)) {
            try IETF.RFC.`5322`.DateTime("1 Jul \(year) 10:52:37 +0200")
        }
    }

    @Test(
        .tags(.`section 4.3`, .`rule obs-day-of-week`, .`rule obs-day`, .`rule obs-hour`, .`rule obs-minute`, .`rule obs-second`, .`rule obs-year`),
        arguments: [
            "Fri, 21 Nov 1997 09(comment):   55  :  06 -0600",
            "Fri , 21 Nov 1997 09:55:06 -0600",
            "(a) Fri (b) , (c) 21 (d) Nov (e) 1997 (f) 09 (g) : (h) 55 (i) : (j) 06 -0600 (k (l))",
            "Fri, 21 Nov 1997 09:55:06 (before the zone) -0600",
        ]
    )
    func `comments may stand around every field, as in Appendix A.6.3`(text: String) throws {
        #expect(try Self.seconds(text) == 880_127_706)
    }

    @Test(.tags(.`rule zone`))
    func `a numeric zone needs white space before it`() {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidTimezone("-0600")) {
            try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06-0600")
        }
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidTimezone("-0600")) {
            try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 (c)-0600")
        }
    }

    @Test(
        .tags(.`rule day`, .`rule month`),
        arguments: [
            "fri, 21 nov 1997 09:55:06 -0600", "FRI, 21 NOV 1997 09:55:06 -0600", "Fri, 21 Nov 1997 09:55:06 cst",
        ]
    )
    func `literals ignore case`(text: String) throws {
        #expect(try Self.seconds(text) == 880_127_706)
    }

    @Test(.tags(.`rule zone`, .`rule obs-zone`), arguments: ["-0000", "A", "z", "Z", "XYZT", "CEST"])
    func `a zone of unknown meaning is held as -0000`(zone: String) throws {
        let date = try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 " + zone)
        #expect(date.isLocalOffsetKnown == false)
        #expect(date.timezoneOffsetSeconds == 0)
        #expect(date.description == "Fri, 21 Nov 1997 09:55:06 -0000")
        #expect(try date.addingSeconds(1).isLocalOffsetKnown == false)
        #expect(try date.startOfDay().isLocalOffsetKnown == false)
    }

    @Test(arguments: ["+0000", "UT", "GMT"])
    func `a zone of Universal Time is known`(zone: String) throws {
        let date = try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 " + zone)
        #expect(date.isLocalOffsetKnown)
        #expect(date.description == "Fri, 21 Nov 1997 09:55:06 +0000")
    }

    @Test(
        .tags(.`rule obs-zone`),
        arguments: [
            ("UT", 0), ("GMT", 0), ("EST", -5), ("EDT", -4), ("CST", -6), ("CDT", -5), ("MST", -7), ("MDT", -6),
            ("PST", -8), ("PDT", -7),
        ]
    )
    func `each zone name of section 4.3 has its offset`(zone: String, hours: Int) throws {
        #expect(try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 " + zone).timezoneOffsetSeconds == hours * 3600)
    }

    @Test(.tags(.`rule obs-zone`), arguments: ["J", "j"])
    func `J is no zone`(zone: String) {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidTimezone(zone)) {
            try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 " + zone)
        }
    }

    @Test(.tags(.`rule zone`))
    func `only the last two digits of a zone are limited`() throws {
        let date = try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 +9959")
        #expect(date.timezoneOffsetSeconds == 99 * 3600 + 59 * 60)
        #expect(date.description.hasSuffix("+9959"))
    }

    @Test(.tags(.`rule zone`), arguments: ["+0060", "-0199", "+9960"])
    func `a zone of 60 minutes or more is refused`(zone: String) {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.invalidTimezone(zone)) {
            try IETF.RFC.`5322`.DateTime("21 Nov 1997 09:55:06 " + zone)
        }
    }

    @Test(.tags(.`rule time`, .`rule time-of-day`, .`rule hour`, .`rule minute`, .`rule second`), arguments: ["9:55:06", "09:5:06", "09:55:6", "009:55:06"])
    func `hour, minute and second are two digits`(time: String) {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.self) {
            try IETF.RFC.`5322`.DateTime("21 Nov 1997 \(time) -0600")
        }
    }

    @Test(.tags(.`section 3.3`, .`rule date-time`), arguments: ["31 Dec 1990 23:59:60 +0000", "31 Dec 1990 15:59:60 -0800"])
    func `second 60 is read at the end of a month in UTC`(text: String) throws {
        let leap = try IETF.RFC.`5322`.DateTime(text)
        #expect(leap.isLeapSecond)
        #expect(leap.secondsSinceEpoch == 662_688_000)
        #expect(leap.description.contains(":59:60 "))
        #expect(try IETF.RFC.`5322`.DateTime(leap.description) == leap)
    }

    @Test
    func `a leap second stands between the seconds around it`() throws {
        let before = try IETF.RFC.`5322`.DateTime("31 Dec 1990 23:59:59 +0000")
        let leap = try IETF.RFC.`5322`.DateTime(leapSecondAfter: before)
        let after = try IETF.RFC.`5322`.DateTime("1 Jan 1991 00:00:00 +0000")
        #expect(before < leap)
        #expect(leap < after)
        #expect(leap != after)
        #expect(leap.withTimezone(offsetSeconds: 3600).description == "Tue, 01 Jan 1991 00:59:60 +0100")
    }

    @Test(arguments: ["30 Dec 1990 23:59:60 +0000", "31 Dec 1990 23:58:60 +0000", "31 Dec 1990 23:59:60 +0100"])
    func `second 60 anywhere else is refused`(text: String) {
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.self) {
            try IETF.RFC.`5322`.DateTime(text)
        }
    }

    @Test(
        .tags(.`section 3.3`, .`rule date-time`, .`rule date`),
        arguments: [
            ("Thu, 13 Feb 1969 23:32:54 -0330", -27_723_426),
            ("Fri, 21 Nov 1997 09:55:06 -0600", 880_127_706),
            ("Fri, 21 Nov 1997 10:01:10 -0600", 880_128_070),
            ("Fri, 21 Nov 1997 11:00:00 -0600", 880_131_600),
            ("Mon, 24 Nov 1997 14:22:01 -0800", 880_410_121),
            ("  21 Nov 1997 10:05:43 -0600", 880_128_343),
            ("21 Nov 1997 10:01:22 -0600", 880_128_082),
            ("Tue, 1 Jul 2003 10:52:37 +0200", 1_057_049_557),
        ]
    )
    func `the dates of Appendix A name their instants`(text: String, instant: Int) throws {
        #expect(try Self.seconds(text) == instant)
    }

    static let faults: [(String, IETF.RFC.`5322`.DateTime.Error)] = [
        ("21 Foo 1997 09:55:06 -0600", .invalidMonth("Foo")),
        ("31 Feb 1997 09:55:06 -0600", .invalidFormat("Date components invalid: dayOutOfRange(31, month: 2, year: 1997)")),
        ("Foo, 21 Nov 1997 09:55:06 -0600", .invalidDayName("Foo")),
        ("00 Nov 1997 09:55:06 -0600", .invalidDay("00")),
        ("32 Nov 1997 09:55:06 -0600", .invalidDay("32")),
        ("121 Nov 1997 09:55:06 -0600", .invalidDay("121")),
        ("(c) 1997 09:55:06 -0600", .invalidDay("1997")), (":", .invalidDay("")),
        ("21 Nov 1 09:55:06 -0600", .invalidYear("1")),
        ("21 Nov 1899 09:55:06 -0600", .invalidYear("1899")),
        ("21 Nov 1234567890 09:55:06 -0600", .invalidYear("1234567890")),
        ("21 Nov 1997 9:55:06 -0600", .invalidHour("9")),
        ("21 Nov 1997 24:55:06 -0600", .invalidHour("24")),
        ("21 Nov 1997 09:60:06 -0600", .invalidMinute("60")),
        ("21 Nov 1997 09:55:61 -0600", .invalidSecond("61")),
        ("21 Nov 1997 09:55:06 -060", .invalidTimezone("-060")),
        ("21 Nov 1997 09:55:06 +0060", .invalidTimezone("+0060")),
        ("21 Nov 1997 09:55:06-0600", .invalidTimezone("-0600")),
        ("Mon, 21 Nov 1997 09:55:06 -0600", .weekdayMismatch(expected: "Mon", actual: "Fri")),
        ("(21 Nov 1997 09:55:06 -0600", .invalidFormat("unterminatedComment")),
        ("21 Nov 1997 09:55:06 -0600 x", .invalidFormat("21 Nov 1997 09:55:06 -0600 x")),
    ]

    @Test(
        .tags(
            .`section 3.3`,
            .`rule date-time`,
            .`rule day-of-week`,
            .`rule day-name`,
            .`rule date`,
            .`rule day`,
            .`rule month`,
            .`rule time`,
            .`rule time-of-day`,
            .`rule hour`,
            .`rule minute`,
            .`rule second`
        ),
        arguments: faults
    )
    func `a fault in a date is named with its text`(_ text: String, _ error: IETF.RFC.`5322`.DateTime.Error) {
        #expect(throws: error) { try IETF.RFC.`5322`.DateTime(text) }
    }

    @Test(
        .tags(.`rule year`),
        arguments: [
            ("21 Nov 49 00:00 +0000", 2049), ("21 Nov 50 00:00 +0000", 1950), ("21 Nov 00 00:00 +0000", 2000),
            ("21 Nov 100 00:00 +0000", 2000), ("21 Nov 1900 00:00 +0000", 1900),
            ("21 Nov 999999999 00:00 +0000", 999_999_999),
        ]
    )
    func `a year of two or three digits counts from 1900 or 2000`(_ text: String, _ year: Int) throws {
        #expect(try IETF.RFC.`5322`.DateTime(text).components.year == year)
    }

    @Test(.tags(.`rule time`, .`rule time-of-day`, .`rule hour`, .`rule minute`, .`rule second`))
    func `the last value of each time field is accepted`() throws {
        let date = try IETF.RFC.`5322`.DateTime("31 Dec 1997 23:59:59 +9959")
        #expect(date.description == "Wed, 31 Dec 1997 23:59:59 +9959")
    }
}
