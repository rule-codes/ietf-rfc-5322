import Byte
import Calendar
import Calendar_Gregorian
import Cursor

extension IETF.RFC.`5322`.DateTime {

    static func read<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) throws(Error) -> Self {
        _ = try skip(&input)

        var weekday: Int?
        let dayName = run(&input, while: isLetter)
        if !dayName.isEmpty {
            guard let found = index(of: dayName, in: dayNames) else {
                throw Error.invalidDayName(text(dayName))
            }
            weekday = found
            _ = try skip(&input)
            guard IETF.RFC.`5322`.Token.take(0x2C, from: &input) else {
                throw Error.invalidFormat("expected ',' after the day name")
            }
            _ = try skip(&input)
        }

        let dayDigits = run(&input, while: isDigit)
        guard (1...2).contains(dayDigits.count), let day = number(dayDigits), (1...31).contains(day) else {
            throw Error.invalidDay(text(dayDigits))
        }
        _ = try skip(&input)

        let monthName = run(&input, while: isLetter)
        guard let month = index(of: monthName, in: monthNames) else {
            throw Error.invalidMonth(text(monthName))
        }
        _ = try skip(&input)

        let year = try year(run(&input, while: isDigit))
        _ = try skip(&input)

        let hourDigits = run(&input, while: isDigit)
        _ = try skip(&input)
        guard IETF.RFC.`5322`.Token.take(0x3A, from: &input) else {
            throw Error.invalidTime(text(hourDigits))
        }
        guard let hour = twoDigits(hourDigits), hour <= 23 else {
            throw Error.invalidHour(text(hourDigits))
        }
        _ = try skip(&input)

        let minuteDigits = run(&input, while: isDigit)
        guard let minute = twoDigits(minuteDigits), minute <= 59 else {
            throw Error.invalidMinute(text(minuteDigits))
        }
        var isSpaced = try skip(&input)

        var second = 0
        if IETF.RFC.`5322`.Token.take(0x3A, from: &input) {
            _ = try skip(&input)
            let secondDigits = run(&input, while: isDigit)
            guard let read = twoDigits(secondDigits), read <= 60 else {
                throw Error.invalidSecond(text(secondDigits))
            }
            second = read
            isSpaced = try skip(&input)
        }

        let zone = try zone(&input, isSpaced: isSpaced)
        _ = try skip(&input)

        let local: Calendar.Gregorian.Moment
        do throws(Calendar.Gregorian.Moment.Error) {
            local = try Calendar.Gregorian.Moment(
                year: year,
                month: month + 1,
                day: day,
                hour: hour,
                minute: minute,
                second: Swift::min(second, 59)
            )
        } catch {
            throw Error.invalidFormat("Date components invalid: \(error)")
        }

        if let weekday {
            let actual = IETF.RFC.`5322`.DateTime.Components(local: local).weekday
            guard actual == weekday else {
                throw Error.weekdayMismatch(expected: dayNames[weekday], actual: dayNames[actual])
            }
        }

        let value = Self(
            secondsSinceEpoch: Int(local.seconds) - zone.seconds,
            timezoneOffsetSeconds: zone.seconds,
            localOffset: zone.isKnown ? .known : .unknown
        )
        return second == 60 ? try Self(leapSecondAfter: value) : value
    }
}

extension IETF.RFC.`5322`.DateTime {

    private static func skip<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(Error) -> Bool {
        var isSpaced = false
        while true {
            if IETF.RFC.`5322`.Whitespace.Folding.read(&input) != nil {
                isSpaced = true
                continue
            }
            do throws(IETF.RFC.`5322`.Token.Error) {
                guard try IETF.RFC.`5322`.Comment.read(&input) != nil else { return isSpaced }
            } catch {
                throw Error.invalidFormat("\(error)")
            }
            isSpaced = false
        }
    }

    private static func zone<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input,
        isSpaced: Bool
    ) throws(Error) -> (seconds: Int, isKnown: Bool) {
        let isEast = IETF.RFC.`5322`.Token.take(0x2B, from: &input)
        if isEast || IETF.RFC.`5322`.Token.take(0x2D, from: &input) {
            let digits = run(&input, while: isDigit)
            let written = (isEast ? "+" : "-") + text(digits)
            guard isSpaced, digits.count == 4, let value = number(digits), value % 100 <= 59 else {
                throw Error.invalidTimezone(written)
            }
            let seconds = value / 100 * 3600 + value % 100 * 60
            return (isEast ? seconds : -seconds, isEast || seconds != 0)
        }

        let name = run(&input, while: isLetter)
        guard !name.isEmpty else {
            throw Error.invalidTimezone(text(run(&input, while: isDigit)))
        }
        guard name.count > 1 else {
            guard name[0].bitPattern | 0x20 != 0x6A else {
                throw Error.invalidTimezone(text(name))
            }
            return (0, false)
        }
        switch String(decoding: name.map { $0.bitPattern & ~0x20 }, as: UTF8.self) {
        case "UT", "GMT": return (0, true)
        case "EDT": return (-4 * 3600, true)
        case "EST", "CDT": return (-5 * 3600, true)
        case "CST", "MDT": return (-6 * 3600, true)
        case "MST", "PDT": return (-7 * 3600, true)
        case "PST": return (-8 * 3600, true)
        default: return (0, false)
        }
    }

    private static func year(_ digits: [Byte]) throws(Error) -> Int {
        guard (2...9).contains(digits.count), let value = number(digits) else {
            throw Error.invalidYear(text(digits))
        }
        switch digits.count {
        case 2: return value < 50 ? 2000 + value : 1900 + value
        case 3: return 1900 + value

        default:
            guard value >= 1900 else { throw Error.invalidYear(text(digits)) }
            return value
        }
    }

    private static func run<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input,
        while predicate: (Byte) -> Bool
    ) -> [Byte] {
        var bytes: [Byte] = []
        while true {
            let mark = input.checkpoint
            guard let byte = input.next(), predicate(byte) else {
                input.seek(to: mark)
                return bytes
            }
            bytes.append(byte)
        }
    }

    private static func isLetter(_ byte: Byte) -> Bool {
        (0x61...0x7A).contains(byte.bitPattern | 0x20)
    }

    private static func isDigit(_ byte: Byte) -> Bool {
        (0x30...0x39).contains(byte.bitPattern)
    }

    private static func number(_ digits: [Byte]) -> Int? {
        guard !digits.isEmpty, digits.count <= 9 else { return nil }
        return digits.reduce(0) { $0 * 10 + Int($1.bitPattern - 0x30) }
    }

    private static func twoDigits(_ digits: [Byte]) -> Int? {
        digits.count == 2 ? number(digits) : nil
    }

    private static func index(of word: [Byte], in names: [String]) -> Int? {
        names.firstIndex { name in
            name.utf8.elementsEqual(word.lazy.map(\.bitPattern)) { $0 | 0x20 == $1 | 0x20 }
        }
    }

    private static func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes.lazy.map(\.bitPattern), as: UTF8.self)
    }
}
